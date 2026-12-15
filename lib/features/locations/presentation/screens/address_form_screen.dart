import '../../../../core/errors/app_exception.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../core/di/auth_dependencies.dart';

import 'package:flutter_map/flutter_map.dart';

import 'package:latlong2/latlong.dart';

import 'package:image_picker/image_picker.dart';

import '../../../../core/di/locations_dependencies.dart';

import '../../../camera/presentation/screens/camera_screen.dart';

class AddressFormScreen extends StatefulWidget {
  final double? latitude;

  final double? longitude;

  final Map<String, dynamic>? initialAddress;

  const AddressFormScreen({
    super.key,

    this.latitude,

    this.longitude,

    this.initialAddress,
  });

  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final _locationsController =
    LocationsDependencies.createLocationOperationsController();

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();

  // Veritabanındaki mevcut adres alanlarını koruyoruz.

  final _cityController = TextEditingController();

  final _districtController = TextEditingController();

  final _neighborhoodController = TextEditingController();

  final _streetController = TextEditingController();

  final _roadController = TextEditingController();

  final _buildingController = TextEditingController();

  final _apartmentController = TextEditingController();

  final _postcodeController = TextEditingController();

  final _descriptionController = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  final List<XFile> _selectedPhotos = [];

  bool _isSaving = false;

  // KONUM KATEGORİLERİ

  String _selectedCategory = 'Diğer';

  static const List<String> _categories = [
    'Ev',

    'İş',

    'Okul',

    'Restoran',

    'Seyahat',

    'Alışveriş',

    'Sağlık',

    'Diğer',
  ];

  static const String _photoBucket = 'konum-fotograflari';

  static const int _maxPhotoCount = 5;

  static const int _maxPhotoSize = 5 * 1024 * 1024;

  static const Color _primaryColor = Color(0xFF5140E8);

  static const Color _pageColor = Color(0xFFF6F4FF);

  static const Color _textColor = Color(0xFF171632);

  static const Color _mutedColor = Color(0xFF77738F);

  static const Color _borderColor = Color(0xFFEAE6FA);

  bool get _hasCoordinates =>
      widget.latitude != null && widget.longitude != null;

  @override
  void initState() {
    super.initState();

    _adresBilgileriniHazirla();
  }

  void _adresBilgileriniHazirla() {
    final address = widget.initialAddress ?? {};

    String ilkDolu(List<String> anahtarlar) {
      for (final anahtar in anahtarlar) {
        final deger = address[anahtar]?.toString().trim();

        if (deger != null && deger.isNotEmpty) return deger;
      }

      return '';
    }

    _cityController.text = ilkDolu(['il', 'province', 'city', 'state']);

    _districtController.text = ilkDolu([
      'ilce',

      'town',

      'city_district',

      'county',
    ]);

    _neighborhoodController.text = ilkDolu([
      'mahalle',

      'neighbourhood',

      'suburb',

      'quarter',

      'village',
    ]);

    _streetController.text = ilkDolu(['cadde', 'road']);

    _roadController.text = ilkDolu(['sokak', 'pedestrian']);

    _buildingController.text = ilkDolu(['bina_no', 'house_number']);

    _apartmentController.text = ilkDolu(['daire_no', 'apartment']);

    _postcodeController.text = ilkDolu(['posta_kodu', 'postcode']);

    _descriptionController.text = ilkDolu(['adres_tarifi', 'description']);
  }

  String _birlesikAdres() {
    final parcaciklar = [
      _cityController.text,

      _districtController.text,

      _neighborhoodController.text,

      _streetController.text,

      _roadController.text,

      _buildingController.text.isEmpty
          ? ''
          : 'Bina No: ${_buildingController.text}',

      _apartmentController.text.isEmpty
          ? ''
          : 'Daire No: ${_apartmentController.text}',

      _postcodeController.text.isEmpty
          ? ''
          : 'Posta Kodu: ${_postcodeController.text}',
    ].map((parca) => parca.trim()).where((parca) => parca.isNotEmpty);

    return parcaciklar.join(', ');
  }

  @override
  void dispose() {
    _nameController.dispose();

    _cityController.dispose();

    _districtController.dispose();

    _neighborhoodController.dispose();

    _streetController.dispose();

    _roadController.dispose();

    _buildingController.dispose();

    _apartmentController.dispose();

    _postcodeController.dispose();

    _descriptionController.dispose();

    super.dispose();
  }

  // --------------------------------------------------

  // MESAJ GÖSTER

  // --------------------------------------------------

  void _mesajGoster(String mesaj, {bool hata = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),

        behavior: SnackBarBehavior.floating,

        backgroundColor: hata ? Colors.red.shade700 : _textColor,

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  // --------------------------------------------------

  // FOTOĞRAF SİL

  // --------------------------------------------------

  void _fotoKaldir(int index) {
    if (_isSaving) return;

    setState(() {
      _selectedPhotos.removeAt(index);
    });
  }

  // --------------------------------------------------

  // FOTOĞRAF UZANTISI

  // --------------------------------------------------

  String _fotoUzantisi(String dosyaAdi) {
    final uzanti = dosyaAdi.split('.').last.toLowerCase();

    if (uzanti == 'png') return 'png';

    if (uzanti == 'webp') return 'webp';

    return 'jpg';
  }

  String _fotoMimeType(String uzanti) {
    switch (uzanti) {
      case 'png':
        return 'image/png';

      case 'webp':
        return 'image/webp';

      default:
        return 'image/jpeg';
    }
  }

  // --------------------------------------------------

  // FOTOĞRAFLARI SUPABASE STORAGE'A YÜKLE

  // --------------------------------------------------

  Future<int> _fotograflariYukle({
    required String userId,
    required dynamic konumId,
  }) async {
    var uploadedCount = 0;
    for (var i = 0; i < _selectedPhotos.length; i++) {
      final photo = _selectedPhotos[i];
      final bytes = await photo.readAsBytes();
      final extension = _fotoUzantisi(photo.name);
      final fileName = '${DateTime.now().microsecondsSinceEpoch}_$i.$extension';
      final path = '$userId/$konumId/$fileName';
      await _locationsController.addLocationPhoto(
        locationId: konumId,
        bucket: _photoBucket,
        path: path,
        bytes: bytes,
        contentType: _fotoMimeType(extension),
      );
      uploadedCount++;
    }
    return uploadedCount;
  }

  // --------------------------------------------------

  // FOTOĞRAF ÖNİZLEMELERİ

  // --------------------------------------------------

  Widget _fotografBolumu() {
    return _kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Container(
                width: 42,

                height: 42,

                decoration: BoxDecoration(
                  color: const Color(0xFFEDEAFF),

                  borderRadius: BorderRadius.circular(13),
                ),

                child: const Icon(
                  Icons.photo_library_rounded,

                  color: _primaryColor,

                  size: 22,
                ),
              ),

              const SizedBox(width: 11),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Fotoğraflar',

                      style: TextStyle(
                        color: _textColor,

                        fontSize: 15,

                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    SizedBox(height: 3),

                    Text(
                      'Bu konuma ait fotoğrafları ekle.',

                      style: TextStyle(color: _mutedColor, fontSize: 11),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,

                  vertical: 7,
                ),

                decoration: BoxDecoration(
                  color: const Color(0xFFEDEAFF),

                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  '${_selectedPhotos.length}/$_maxPhotoCount',

                  style: const TextStyle(
                    color: _primaryColor,

                    fontSize: 12,

                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          if (_selectedPhotos.isEmpty)
            Container(
              width: double.infinity,

              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),

              decoration: BoxDecoration(
                color: const Color(0xFFFAF9FF),

                borderRadius: BorderRadius.circular(15),

                border: Border.all(color: _borderColor),
              ),

              child: const Column(
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,

                    color: _primaryColor,

                    size: 35,
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Henüz fotoğraf eklenmedi',

                    style: TextStyle(
                      color: _textColor,

                      fontSize: 13,

                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  SizedBox(height: 4),

                  Text(
                    'İstersen galeri veya kamerayı kullanabilirsin.',

                    textAlign: TextAlign.center,

                    style: TextStyle(color: _mutedColor, fontSize: 11),
                  ),
                ],
              ),
            )
          else
            SizedBox(
              height: 100,

              child: ListView.separated(
                scrollDirection: Axis.horizontal,

                itemCount: _selectedPhotos.length,

                separatorBuilder: (_, _) => const SizedBox(width: 10),

                itemBuilder: (context, index) {
                  final foto = _selectedPhotos[index];

                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),

                        child: FutureBuilder<Uint8List>(
                          future: foto.readAsBytes(),

                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              return Image.memory(
                                snapshot.data!,

                                width: 100,

                                height: 100,

                                fit: BoxFit.cover,
                              );
                            }

                            return Container(
                              width: 100,

                              height: 100,

                              color: _pageColor,

                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,

                                  color: _primaryColor,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      Positioned(
                        top: 5,

                        right: 5,

                        child: Material(
                          color: Colors.black54,

                          shape: const CircleBorder(),

                          child: InkWell(
                            customBorder: const CircleBorder(),

                            onTap: () => _fotoKaldir(index),

                            child: const Padding(
                              padding: EdgeInsets.all(5),

                              child: Icon(
                                Icons.close_rounded,

                                color: Colors.white,

                                size: 15,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _isSaving || _selectedPhotos.length >= _maxPhotoCount
                      ? null
                      : _galeridenSec,

                  icon: const Icon(Icons.photo_library_outlined, size: 19),

                  label: const Text('Galeri'),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primaryColor,

                    padding: const EdgeInsets.symmetric(vertical: 13),

                    side: const BorderSide(color: _borderColor),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _isSaving || _selectedPhotos.length >= _maxPhotoCount
                      ? null
                      : _kameradanCek,

                  icon: const Icon(Icons.camera_alt_outlined, size: 19),

                  label: const Text('Kamera'),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: _primaryColor,

                    padding: const EdgeInsets.symmetric(vertical: 13),

                    side: const BorderSide(color: _borderColor),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          const Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 14, color: _mutedColor),

              SizedBox(width: 6),

              Expanded(
                child: Text(
                  'Fotoğraflarını yalnızca sen görüntüleyebilirsin.',

                  style: TextStyle(color: _mutedColor, fontSize: 10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _galeridenSec() async {
    await _tekFotoEkle(ImageSource.gallery);
  }

  Future<void> _kameradanCek() async {
    await _tekFotoEkle(ImageSource.camera);
  }

  Future<void> _tekFotoEkle(ImageSource kaynak) async {
    if (_isSaving) return;

    if (_selectedPhotos.length >= _maxPhotoCount) {
      _mesajGoster('Bir konuma en fazla 5 fotoğraf ekleyebilirsin.');

      return;
    }

    try {
      XFile? foto;

      if (kaynak == ImageSource.camera) {
        foto = await Navigator.of(
          context,
        ).push<XFile>(MaterialPageRoute(builder: (_) => const CameraScreen()));
      } else {
        foto = await _imagePicker.pickImage(
          source: ImageSource.gallery,

          imageQuality: 85,

          maxWidth: 1920,
        );
      }

      if (foto == null || !mounted) return;

      final bytes = await foto.readAsBytes();

      if (bytes.length > _maxPhotoSize) {
        _mesajGoster('Fotoğraf boyutu 5 MB sınırını aşıyor.', hata: true);

        return;
      }

      if (_selectedPhotos.length >= _maxPhotoCount) {
        _mesajGoster('Bir konuma en fazla 5 fotoğraf ekleyebilirsin.');

        return;
      }

      setState(() {
        _selectedPhotos.add(foto!);
      });
    } catch (e) {
      debugPrint('Fotoğraf ekleme hatası: $e');

      _mesajGoster('Fotoğraf eklenirken bir hata oluştu.', hata: true);
    }
  }

  // --------------------------------------------------

  // GENEL KART TASARIMI

  // --------------------------------------------------

  Widget _kart({required Widget child}) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(19),

        border: Border.all(color: _borderColor),

        boxShadow: [
          BoxShadow(
            color: _primaryColor.withValues(alpha: 0.035),

            blurRadius: 14,

            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: child,
    );
  }

  // --------------------------------------------------

  // ALAN TASARIMI

  // --------------------------------------------------

  InputDecoration _inputDecoration({
    required String label,

    required IconData icon,

    String? hint,
  }) {
    return InputDecoration(
      labelText: label,

      hintText: hint,

      prefixIcon: Icon(icon, color: _primaryColor, size: 20),

      filled: true,

      fillColor: const Color(0xFFFAF9FF),

      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),

        borderSide: const BorderSide(color: _borderColor),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),

        borderSide: const BorderSide(color: _borderColor),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),

        borderSide: const BorderSide(color: _primaryColor, width: 1.4),
      ),
    );
  }

  Widget _adresAlani({
    required String label,

    required IconData icon,

    required TextEditingController controller,

    TextInputType keyboardType = TextInputType.streetAddress,

    int maxLength = 100,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: TextFormField(
        controller: controller,

        textCapitalization: TextCapitalization.words,

        keyboardType: keyboardType,

        maxLength: maxLength,

        decoration: _inputDecoration(
          label: label,

          icon: icon,
        ).copyWith(counterText: ''),
      ),
    );
  }

  // --------------------------------------------------

  // HARİTA ÖNİZLEMESİ

  // --------------------------------------------------

  Widget _haritaOnizleme() {
    return Container(
      height: 145,

      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        color: const Color(0xFFEDEAFF),

        borderRadius: BorderRadius.circular(17),

        border: Border.all(color: _borderColor),
      ),

      child: _hasCoordinates
          ? Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(widget.latitude!, widget.longitude!),

                    initialZoom: 15,

                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  ),

                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',

                      userAgentPackageName: 'com.example.konum_uygulamasi',
                    ),

                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(widget.latitude!, widget.longitude!),

                          width: 45,

                          height: 45,

                          child: const Icon(
                            Icons.location_pin,

                            color: _primaryColor,

                            size: 43,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                Positioned(
                  left: 10,

                  top: 10,

                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,

                      vertical: 6,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle_rounded,

                          color: Color(0xFF28A879),

                          size: 14,
                        ),

                        SizedBox(width: 5),

                        Text(
                          'Konum seçildi',

                          style: TextStyle(
                            color: _textColor,

                            fontSize: 10,

                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Icon(
                    Icons.location_searching_rounded,

                    color: _primaryColor,

                    size: 30,
                  ),

                  SizedBox(height: 7),

                  Text(
                    'Haritadan bir konum seç',

                    style: TextStyle(color: _mutedColor, fontSize: 12),
                  ),
                ],
              ),
            ),
    );
  }

  // --------------------------------------------------

  // KONUM VE ADRES BÖLÜMÜ

  // --------------------------------------------------

  Widget _konumBilgileri() {
    return _kart(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Konum bilgileri',

            style: TextStyle(
              color: _textColor,

              fontSize: 15,

              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Bu yeri daha sonra kolayca bulabilmen için tanımla.',

            style: TextStyle(color: _mutedColor, fontSize: 11),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _nameController,

            textCapitalization: TextCapitalization.sentences,

            maxLength: 60,

            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Konum adı zorunludur.';
              }

              return null;
            },

            decoration: _inputDecoration(
              label: 'Konum adı',

              icon: Icons.bookmark_outline_rounded,

              hint: 'Örn. Evim, İş yerim',
            ).copyWith(counterText: ''),
          ),

          const SizedBox(height: 13),

          // YENİ: KATEGORİ SEÇİMİ
          DropdownButtonFormField<String>(
            initialValue: _selectedCategory,

            decoration: _inputDecoration(
              label: 'Konum kategorisi',

              icon: Icons.category_outlined,

              hint: 'Kategori seç',
            ),

            items: _categories.map((category) {
              return DropdownMenuItem<String>(
                value: category,

                child: Text(category),
              );
            }).toList(),

            onChanged: _isSaving
                ? null
                : (value) {
                    if (value == null) return;

                    setState(() {
                      _selectedCategory = value;
                    });
                  },
          ),

          const SizedBox(height: 13),

          _adresAlani(
            label: 'İl',

            icon: Icons.location_city_outlined,

            controller: _cityController,
          ),

          _adresAlani(
            label: 'İlçe',

            icon: Icons.location_on_outlined,

            controller: _districtController,
          ),

          _adresAlani(
            label: 'Mahalle',

            icon: Icons.holiday_village_outlined,

            controller: _neighborhoodController,
          ),

          _adresAlani(
            label: 'Cadde',

            icon: Icons.signpost_outlined,

            controller: _streetController,
          ),

          _adresAlani(
            label: 'Sokak',

            icon: Icons.route_outlined,

            controller: _roadController,
          ),

          _adresAlani(
            label: 'Bina No',

            icon: Icons.home_work_outlined,

            controller: _buildingController,

            keyboardType: TextInputType.text,
          ),

          _adresAlani(
            label: 'Daire No',

            icon: Icons.door_front_door_outlined,

            controller: _apartmentController,

            keyboardType: TextInputType.text,
          ),

          _adresAlani(
            label: 'Posta Kodu',

            icon: Icons.markunread_mailbox_outlined,

            controller: _postcodeController,

            keyboardType: TextInputType.number,

            maxLength: 20,
          ),

          TextFormField(
            controller: _descriptionController,

            textCapitalization: TextCapitalization.sentences,

            keyboardType: TextInputType.multiline,

            minLines: 2,

            maxLines: 3,

            maxLength: 250,

            decoration: _inputDecoration(
              label: 'Adres tarifi (isteğe bağlı)',

              icon: Icons.edit_note_rounded,

              hint: 'Örn. mavi kapının karşısı',
            ).copyWith(alignLabelWithHint: true, counterText: ''),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------

  // KONUMU KAYDET

  // --------------------------------------------------

  Future<void> _kaydet() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final birlesikAdres = _birlesikAdres();

    if (birlesikAdres.isEmpty) {
      _mesajGoster('En az bir adres alanını doldurun.', hata: true);

      return;
    }

    final kullanici = AuthDependencies.createGetCurrentUserUseCase()();

    if (kullanici == null) {
      _mesajGoster('Oturum açmanız gerekiyor.', hata: true);

      return;
    }

    if (!_hasCoordinates) {
      _mesajGoster('Konum koordinatları bulunamadı.', hata: true);

      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final kaydedilenKonum = await _locationsController.createLocation({
        'user_id': kullanici.id,
        'konum_adi': _nameController.text.trim(),
        'kategori': _selectedCategory,
        'il': _cityController.text.trim(),
        'ilce': _districtController.text.trim(),
        'mahalle': _neighborhoodController.text.trim(),
        'cadde': _streetController.text.trim(),
        'sokak': _roadController.text.trim(),
        'bina_no': _buildingController.text.trim(),
        'daire_no': _apartmentController.text.trim(),
        'posta_kodu': _postcodeController.text.trim(),
        'adres_tarifi': _descriptionController.text.trim(),
        'adres': birlesikAdres,
        'enlem': widget.latitude,
        'boylam': widget.longitude,
      });

      int yuklenenFotoSayisi = 0;

      String? fotoYuklemeHatasi;

      // Fotoğrafları yükle

      if (_selectedPhotos.isNotEmpty) {
        try {
          yuklenenFotoSayisi = await _fotograflariYukle(
            userId: kullanici.id,

            konumId: kaydedilenKonum['id'],
          );
        } catch (e) {
          fotoYuklemeHatasi = e.toString();

          debugPrint('Fotoğraflar yüklenemedi: $e');
        }
      }

      if (!mounted) return;

      String mesaj;

      if (fotoYuklemeHatasi == null) {
        mesaj = _selectedPhotos.isEmpty
            ? 'Konum başarıyla kaydedildi.'
            : 'Konum ve $yuklenenFotoSayisi fotoğraf kaydedildi.';
      } else {
        mesaj =
            'Konum kaydedildi ancak bazı fotoğraflar yüklenemedi. '
            '$yuklenenFotoSayisi fotoğraf yüklendi.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mesaj), behavior: SnackBarBehavior.floating),
      );

      Navigator.of(context).pop(true);
    } on AppException catch (e) {
      _mesajGoster('Kayıt hatası: ${e.message}', hata: true);
    } catch (e) {
      debugPrint('Konum kaydetme hatası: $e');

      _mesajGoster('Konum kaydedilemedi. Tekrar deneyin.', hata: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // --------------------------------------------------

  // ANA EKRAN

  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageColor,

      appBar: AppBar(
        backgroundColor: _pageColor,

        elevation: 0,

        scrolledUnderElevation: 0,

        iconTheme: const IconThemeData(color: _textColor),

        title: const Text(
          'Yeni konum',

          style: TextStyle(
            color: _textColor,

            fontSize: 19,

            fontWeight: FontWeight.w900,
          ),
        ),
      ),

      // Alt kısımda sabit kaydet butonu.
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(18, 8, 18, 14),

        child: SizedBox(
          height: 54,

          child: ElevatedButton.icon(
            onPressed: _isSaving ? null : _kaydet,

            icon: _isSaving
                ? const SizedBox(
                    width: 19,

                    height: 19,

                    child: CircularProgressIndicator(
                      color: Colors.white,

                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.check_rounded, size: 20),

            label: Text(
              _isSaving ? 'Kaydediliyor...' : 'Konumu Kaydet',

              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),

            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,

              foregroundColor: Colors.white,

              disabledBackgroundColor: _primaryColor.withValues(alpha: 0.6),

              elevation: 0,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),
      ),

      body: Form(
        key: _formKey,

        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 5, 18, 22),

          children: [
            // Üst açıklama

            Container(
              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5140E8), Color(0xFF7868F4)],

                  begin: Alignment.topLeft,

                  end: Alignment.bottomRight,
                ),

                borderRadius: BorderRadius.circular(19),
              ),

              child: const Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        Text(
                          'Yeni bir yer kaydet',

                          style: TextStyle(
                            color: Colors.white,

                            fontSize: 17,

                            fontWeight: FontWeight.w900,
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          'Konumunu, adresini ve fotoğraflarını '
                          'tek yerde sakla.',

                          style: TextStyle(
                            color: Color(0xFFE8E5FF),

                            fontSize: 11,

                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(width: 10),

                  Icon(
                    Icons.add_location_alt_rounded,

                    color: Colors.white,

                    size: 36,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 17),

            // Harita
            const Text(
              'Seçtiğin konum',

              style: TextStyle(
                color: _textColor,

                fontSize: 14,

                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 9),

            _haritaOnizleme(),

            if (_hasCoordinates) ...[
              const SizedBox(height: 7),

              Text(
                '${widget.latitude!.toStringAsFixed(6)}  •  '
                '${widget.longitude!.toStringAsFixed(6)}',

                style: const TextStyle(color: _mutedColor, fontSize: 10),
              ),
            ],

            const SizedBox(height: 18),

            // Konum adı, kategori ve adres
            _konumBilgileri(),

            const SizedBox(height: 15),

            // Fotoğraflar
            _fotografBolumu(),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
