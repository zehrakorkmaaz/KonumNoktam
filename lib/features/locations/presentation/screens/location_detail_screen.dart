import 'package:flutter/material.dart';

import '../../../../core/di/auth_dependencies.dart';

import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/locations_dependencies.dart';
import '../../../camera/presentation/screens/camera_screen.dart';

class LocationDetailScreen extends StatefulWidget {
  final Map<String, dynamic> konum;
  final VoidCallback? onShowOnMap;
  const LocationDetailScreen({
    super.key,
    required this.konum,
    this.onShowOnMap,
  });
  @override
  State<LocationDetailScreen> createState() => _LocationDetailScreenState();
}

class _LocationDetailScreenState extends State<LocationDetailScreen> {
  final _geocoding = LocationsDependencies.createGeocodingUseCase();
  final _locationsController =
    LocationsDependencies.createLocationOperationsController();
  static const Color _primary = Color(0xFF5140E8);
  static const Color _page = Color(0xFFF5F2FF);
  static const Color _text = Color(0xFF171632);
  static const Color _muted = Color(0xFF65617F);
  static const String _bucket = 'konum-fotograflari';
  static const int _maxFotoSayisi = 5;
  static const int _maxDosyaBoyutu = 5 * 1024 * 1024;
  final ImagePicker _imagePicker = ImagePicker();
  List<Map<String, dynamic>> _fotograflar = [];
  final TextEditingController _konumAdiController = TextEditingController();
  final TextEditingController _ilController = TextEditingController();
  final TextEditingController _ilceController = TextEditingController();
  final TextEditingController _mahalleController = TextEditingController();
  final TextEditingController _caddeController = TextEditingController();
  final TextEditingController _sokakController = TextEditingController();
  final TextEditingController _binaNoController = TextEditingController();
  final TextEditingController _daireNoController = TextEditingController();
  final TextEditingController _postaKoduController = TextEditingController();
  final TextEditingController _adresTarifiController = TextEditingController();
  final TextEditingController _eskiAdresController = TextEditingController();
  static const List<String> _kategoriler = [
    'Ev',
    'İş',
    'Okul',
    'Restoran',
    'Seyahat',
    'Alışveriş',
    'Sağlık',
    'Diğer',
  ];
  String _selectedCategory = 'Diğer';
  List<Map<String, dynamic>> _iller = [];
  List<String> _ilceler = [];
  bool _adresVerileriYukleniyor = false;
  bool _duzenlemeModu = false;
  bool _fotograflarYukleniyor = true;
  bool _islemDevamEdiyor = false;
  String? get _userId => AuthDependencies.createGetCurrentUserUseCase()()?.id;
  int? get _konumId {
    return int.tryParse(widget.konum['id']?.toString() ?? '');
  }

  @override
  void initState() {
    super.initState();
    _konumAdiController.text = widget.konum['konum_adi']?.toString() ?? '';
    _adresAlanlariniDoldur();
    // Liste ekranından eksik sütunlarla gelinmiş olsa bile detay kaydını
    // Supabase'den tam olarak alıp form alanlarını güncelle.
    _konumBilgileriniGetir();
    _adresVerileriniGetir();
    _fotograflariGetir();
  }

  @override
  void dispose() {
    _konumAdiController.dispose();
    _ilController.dispose();
    _ilceController.dispose();
    _mahalleController.dispose();
    _caddeController.dispose();
    _sokakController.dispose();
    _binaNoController.dispose();
    _daireNoController.dispose();
    _postaKoduController.dispose();
    _adresTarifiController.dispose();
    _eskiAdresController.dispose();
    super.dispose();
  }

  String _tarihFormatla(dynamic deger) {
    if (deger == null) return 'Tarih belirtilmemiş';
    final tarih = DateTime.tryParse(deger.toString());
    if (tarih == null) return 'Tarih belirtilmemiş';
    final yerel = tarih.toLocal();
    return '${yerel.day.toString().padLeft(2, '0')}.'
        '${yerel.month.toString().padLeft(2, '0')}.'
        '${yerel.year}';
  }

  void _mesajGoster(String mesaj, {bool hata = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),
        behavior: SnackBarBehavior.floating,
        backgroundColor: hata ? Colors.red.shade700 : _text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _kopyala(String deger) async {
    await Clipboard.setData(ClipboardData(text: deger));
    _mesajGoster('Panoya kopyalandı.');
  }

  void _haritayiAc() {
    final callback = widget.onShowOnMap;
    if (callback == null) return;
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      callback();
    });
  }

  Future<void> _adresVerileriniGetir() async {
    if (mounted) setState(() => _adresVerileriYukleniyor = true);
    try {
      final decoded = await _geocoding.getProvinces();
      final data = decoded['data'];
      if (data is! List) throw Exception('İl verisi beklenen biçimde değil.');
      final iller = <Map<String, dynamic>>[];
      for (final item in data) {
        if (item is! Map) continue;
        final name = item['name']?.toString().trim() ?? '';
        if (name.isEmpty) continue;
        final rawDistricts = item['districts'];
        final districts = <String>[];
        if (rawDistricts is List) {
          for (final district in rawDistricts) {
            final districtName = district is Map
                ? district['name']?.toString().trim() ?? ''
                : district.toString().trim();
            if (districtName.isNotEmpty) districts.add(districtName);
          }
        }
        iller.add({'name': name, 'districts': districts});
      }
      iller.sort(
        (a, b) => (a['name'] as String).compareTo(b['name'] as String),
      );
      if (!mounted) return;
      setState(() {
        _iller = iller;
        _adresVerileriYukleniyor = false;
        _ilceleriGuncelle();
      });
    } catch (e) {
      debugPrint('İl/ilçe verileri yüklenemedi: $e');
      if (mounted) setState(() => _adresVerileriYukleniyor = false);
    }
  }

  void _ilceleriGuncelle() {
    final seciliIl = _iller.where(
      (il) =>
          (il['name'] as String).toLowerCase() ==
          _ilController.text.trim().toLowerCase(),
    );
    _ilceler = seciliIl.isEmpty
        ? <String>[]
        : List<String>.from(seciliIl.first['districts'] as List);
    _ilceler.sort();
  }

  Future<void> _adresSecimListesiniAc({
    required String baslik,
    required List<String> secenekler,
    required TextEditingController controller,
    required ValueChanged<String> onSelected,
  }) async {
    if (_adresVerileriYukleniyor) {
      _mesajGoster('Adres listesi yükleniyor, lütfen bekle.');
      return;
    }
    if (secenekler.isEmpty) {
      _mesajGoster('Önce geçerli bir il seçmelisin.');
      return;
    }
    final aramaController = TextEditingController();
    String arama = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filtrelenmis = secenekler
                .where(
                  (secenek) => secenek.toLowerCase().contains(
                    arama.trim().toLowerCase(),
                  ),
                )
                .toList();
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  18,
                  18,
                  18 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.68,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        baslik,
                        style: const TextStyle(
                          color: _text,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: aramaController,
                        autofocus: true,
                        onChanged: (value) =>
                            setSheetState(() => arama = value),
                        decoration: InputDecoration(
                          hintText: '$baslik ara...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          filled: true,
                          fillColor: _page,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(13),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: filtrelenmis.isEmpty
                            ? const Center(
                                child: Text('Eşleşen sonuç bulunamadı.'),
                              )
                            : ListView.builder(
                                itemCount: filtrelenmis.length,
                                itemBuilder: (context, index) {
                                  final secenek = filtrelenmis[index];
                                  return ListTile(
                                    dense: true,
                                    title: Text(secenek),
                                    trailing: controller.text == secenek
                                        ? const Icon(
                                            Icons.check,
                                            color: _primary,
                                          )
                                        : null,
                                    onTap: () {
                                      onSelected(secenek);
                                      Navigator.pop(sheetContext);
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    aramaController.dispose();
  }

  Widget _adresSecimAlani({
    required String baslik,
    required TextEditingController controller,
    required List<String> secenekler,
    required VoidCallback onChanged,
    bool enabled = true,
  }) {
    return InkWell(
      onTap: enabled
          ? () => _adresSecimListesiniAc(
              baslik: baslik,
              secenekler: secenekler,
              controller: controller,
              onSelected: (value) {
                setState(() {
                  controller.text = value;
                  onChanged();
                });
              },
            )
          : null,
      borderRadius: BorderRadius.circular(13),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: baslik,
          hintText: enabled ? 'Seçmek için dokun' : 'Önce il seç',
          suffixIcon: const Icon(Icons.search_rounded, color: _primary),
          filled: true,
          fillColor: enabled ? _page : Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 13,
          ),
        ),
        child: Text(
          controller.text.isEmpty ? 'Seçilmedi' : controller.text,
          style: TextStyle(
            color: controller.text.isEmpty ? _muted : _text,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _kompaktAdresAlani({
    required String baslik,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: _text,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: baslik,
        isDense: true,
        filled: true,
        fillColor: _page,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _adresBilgileriBolumu({
    required bool duzenleme,
    required bool yapilandirilmisAdresVar,
    required String adres,
    required List<Map<String, String>> adresAlanlari,
  }) {
    Widget gorunumSatiri(String baslik, String deger) {
      if (deger.trim().isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 105,
              child: Text(
                baslik,
                style: const TextStyle(
                  color: _muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Text(
                deger,
                style: const TextStyle(
                  color: _text,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(),
              padding: EdgeInsets.zero,
              tooltip: 'Kopyala',
              onPressed: () => _kopyala(deger),
              icon: const Icon(Icons.copy_rounded, size: 16, color: _primary),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9E3FC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Adres Bilgileri',
            style: TextStyle(
              color: _text,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          if (duzenleme) ...[
            _adresSecimAlani(
              baslik: 'İl',
              controller: _ilController,
              secenekler: _iller.map((e) => e['name'] as String).toList(),
              onChanged: () {
                _ilceleriGuncelle();
                _ilceController.clear();
                _mahalleController.clear();
              },
            ),
            const SizedBox(height: 10),
            _adresSecimAlani(
              baslik: 'İlçe',
              controller: _ilceController,
              secenekler: _ilceler,
              enabled: _ilController.text.trim().isNotEmpty,
              onChanged: () => _mahalleController.clear(),
            ),
            const SizedBox(height: 10),
            _kompaktAdresAlani(
              baslik: 'Mahalle',
              controller: _mahalleController,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _kompaktAdresAlani(
                    baslik: 'Cadde',
                    controller: _caddeController,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _kompaktAdresAlani(
                    baslik: 'Sokak',
                    controller: _sokakController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _kompaktAdresAlani(
                    baslik: 'Bina No',
                    controller: _binaNoController,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _kompaktAdresAlani(
                    baslik: 'Daire No',
                    controller: _daireNoController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _kompaktAdresAlani(
              baslik: 'Posta Kodu',
              controller: _postaKoduController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            _kompaktAdresAlani(
              baslik: 'Adres Tarifi',
              controller: _adresTarifiController,
              maxLines: 2,
            ),
          ] else if (yapilandirilmisAdresVar) ...[
            ...adresAlanlari.map(
              (alan) => gorunumSatiri(
                alan['baslik']!,
                widget.konum[alan['anahtar']]?.toString() ?? '',
              ),
            ),
          ] else ...[
            Text(
              adres.isEmpty ? 'Adres bilgisi bulunamadı.' : adres,
              style: const TextStyle(color: _text, fontSize: 13, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _konumBilgileriniGetir() async {
    final userId = _userId;
    final konumId = _konumId;
    if (userId == null || konumId == null) {
      debugPrint('Konum detayları alınamadı: kullanıcı veya konum ID eksik.');
      return;
    }
    try {
      final kayit = await _locationsController.getLocation(konumId);
      if (kayit == null || !mounted) {
        debugPrint('Konum detay kaydı bulunamadı: $konumId');
        return;
      }
      final tamKonum = Map<String, dynamic>.from(kayit);
      setState(() {
        // Ekrana gelen kısmi kayıt, veritabanından alınan tam kayıtla tamamlanır.
        widget.konum.addAll(tamKonum);
        _konumAdiController.text =
            tamKonum['konum_adi']?.toString() ?? _konumAdiController.text;
        _ilController.text = tamKonum['il']?.toString() ?? _ilController.text;
        _ilceController.text =
            tamKonum['ilce']?.toString() ?? _ilceController.text;
        _mahalleController.text =
            tamKonum['mahalle']?.toString() ?? _mahalleController.text;
        _caddeController.text =
            tamKonum['cadde']?.toString() ?? _caddeController.text;
        _sokakController.text =
            tamKonum['sokak']?.toString() ?? _sokakController.text;
        _binaNoController.text =
            tamKonum['bina_no']?.toString() ?? _binaNoController.text;
        _daireNoController.text =
            tamKonum['daire_no']?.toString() ?? _daireNoController.text;
        _postaKoduController.text =
            tamKonum['posta_kodu']?.toString() ?? _postaKoduController.text;
        _adresTarifiController.text =
            tamKonum['adres_tarifi']?.toString() ?? _adresTarifiController.text;
        _eskiAdresController.text =
            tamKonum['adres']?.toString() ?? _eskiAdresController.text;
        final kategori = tamKonum['kategori']?.toString().trim();
        if (kategori != null && _kategoriler.contains(kategori)) {
          _selectedCategory = kategori;
        }
        _ilceleriGuncelle();
      });
    } catch (e, stackTrace) {
      debugPrint('Konum detayları Supabase üzerinden alınamadı: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void _adresAlanlariniDoldur() {
    _ilController.text = widget.konum['il']?.toString() ?? '';
    _ilceController.text = widget.konum['ilce']?.toString() ?? '';
    _mahalleController.text = widget.konum['mahalle']?.toString() ?? '';
    _caddeController.text = widget.konum['cadde']?.toString() ?? '';
    _sokakController.text = widget.konum['sokak']?.toString() ?? '';
    _binaNoController.text = widget.konum['bina_no']?.toString() ?? '';
    _daireNoController.text = widget.konum['daire_no']?.toString() ?? '';
    _postaKoduController.text = widget.konum['posta_kodu']?.toString() ?? '';
    _adresTarifiController.text =
        widget.konum['adres_tarifi']?.toString() ?? '';
    _eskiAdresController.text = widget.konum['adres']?.toString() ?? '';
    final kategori = widget.konum['kategori']?.toString() ?? 'Diğer';
    _selectedCategory = _kategoriler.contains(kategori) ? kategori : 'Diğer';
  }

  String _birlesikAdresiOlustur() {
    final parcalar = [
      _mahalleController.text,
      _caddeController.text,
      _sokakController.text,
      _binaNoController.text.isEmpty ? '' : 'No: ${_binaNoController.text}',
      _daireNoController.text.isEmpty
          ? ''
          : 'Daire: ${_daireNoController.text}',
      _ilceController.text,
      _ilController.text,
      _postaKoduController.text,
      _adresTarifiController.text,
    ].map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    if (parcalar.isNotEmpty) return parcalar.join(', ');
    return _eskiAdresController.text.trim();
  }

  void _duzenlemeyiBaslat() {
    _konumAdiController.text = widget.konum['konum_adi']?.toString() ?? '';
    _adresAlanlariniDoldur();
    setState(() => _duzenlemeModu = true);
  }

  void _duzenlemeyiIptalEt() {
    _konumAdiController.text = widget.konum['konum_adi']?.toString() ?? '';
    _adresAlanlariniDoldur();
    setState(() => _duzenlemeModu = false);
  }

  Future<void> _konumBilgileriniKaydet() async {
    final userId = _userId;
    final konumId = _konumId;
    if (userId == null || konumId == null) {
      _mesajGoster('Kullanıcı veya konum bilgisi bulunamadı.', hata: true);
      return;
    }
    final yeniAd = _konumAdiController.text.trim();
    final yeniAdres = _birlesikAdresiOlustur();
    if (yeniAd.isEmpty || yeniAdres.isEmpty) {
      _mesajGoster('Konum adı ve adres boş bırakılamaz.', hata: true);
      return;
    }
    setState(() => _islemDevamEdiyor = true);
    try {
      final sonuc = await _locationsController.updateLocation(
        locationId: konumId,
        values: {
          'konum_adi': yeniAd,
          'kategori': _selectedCategory,
          'il': _ilController.text.trim(),
          'ilce': _ilceController.text.trim(),
          'mahalle': _mahalleController.text.trim(),
          'cadde': _caddeController.text.trim(),
          'sokak': _sokakController.text.trim(),
          'bina_no': _binaNoController.text.trim(),
          'daire_no': _daireNoController.text.trim(),
          'posta_kodu': _postaKoduController.text.trim(),
          'adres_tarifi': _adresTarifiController.text.trim(),
          'adres': yeniAdres,
        },
      );
      if (sonuc == null) {
        _mesajGoster(
          'Konum güncellenemedi. Kayıt bulunamadı veya yetki sorunu var.',
          hata: true,
        );
        return;
      }
      if (!mounted) return;
      setState(() {
        widget.konum.addAll(Map<String, dynamic>.from(sonuc));
        _konumAdiController.text = yeniAd;
        _eskiAdresController.text = yeniAdres;
        _duzenlemeModu = false;
      });
      _mesajGoster('Konum bilgileri kaydedildi.');
    } catch (e) {
      debugPrint('Konum bilgileri kaydedilemedi: $e');
      _mesajGoster(
        'Konum bilgileri kaydedilemedi. Veritabanı sütunlarını kontrol et.',
        hata: true,
      );
    } finally {
      if (mounted) setState(() => _islemDevamEdiyor = false);
    }
  }

  Color _kategoriRengi(String kategori) {
    switch (kategori) {
      case 'Ev':
        return const Color(0xFF8063F5);
      case 'İş':
        return const Color(0xFF3985D6);
      case 'Okul':
        return const Color(0xFFE89A35);
      case 'Restoran':
        return const Color(0xFFE56B9B);
      case 'Seyahat':
        return const Color(0xFF20A88A);
      case 'Alışveriş':
        return const Color(0xFFDB8A42);
      case 'Sağlık':
        return const Color(0xFFDC6262);
      default:
        return const Color(0xFF85819B);
    }
  }

  Widget _kategoriSecici() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9E3FC)),
      ),
      child: Row(
        children: [
          const Icon(Icons.category_outlined, color: _primary),
          const SizedBox(width: 13),
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: InputBorder.none,
              ),
              items: _kategoriler
                  .map(
                    (kategori) => DropdownMenuItem(
                      value: kategori,
                      child: Text(kategori),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedCategory = value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _duzenlemeAlani({
    required IconData icon,
    required String baslik,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9E3FC)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _primary, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  style: const TextStyle(
                    fontSize: 11,
                    color: _muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller,
                  maxLines: maxLines,
                  style: const TextStyle(
                    fontSize: 13,
                    color: _text,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: '$baslik girin',
                    isDense: true,
                    filled: true,
                    fillColor: _page,
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _fotograflariGetir() async {
    final userId = _userId;
    final konumId = _konumId;
    if (userId == null || konumId == null) {
      if (mounted) {
        setState(() {
          _fotograflarYukleniyor = false;
        });
      }
      return;
    }
    try {
      final yeniFotograflar = await _locationsController.getLocationPhotos(
        konumId,
      );
      if (!mounted) return;
      setState(() {
        _fotograflar = yeniFotograflar;
        _fotograflarYukleniyor = false;
      });
    } catch (e) {
      debugPrint('Fotoğraflar getirilemedi: $e');
      if (!mounted) return;
      setState(() {
        _fotograflarYukleniyor = false;
      });
      _mesajGoster('Fotoğraflar yüklenirken bir hata oluştu.', hata: true);
    }
  }

  Future<void> _fotoKaynakSec() async {
    if (_islemDevamEdiyor) return;
    if (_fotograflar.length >= _maxFotoSayisi) {
      _mesajGoster('Bir konuma en fazla 5 fotoğraf ekleyebilirsin.');
      return;
    }
    final kaynak = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Fotoğraf Ekle',
                  style: TextStyle(
                    color: _text,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 15),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_rounded,
                    color: _primary,
                  ),
                  title: const Text('Galeriden Seç'),
                  onTap: () {
                    Navigator.pop(context, ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_rounded,
                    color: _primary,
                  ),
                  title: const Text('Kamerayla Fotoğraf Çek'),
                  onTap: () {
                    Navigator.pop(context, ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    if (kaynak == null || !mounted) return;
    await _fotoSecVeYukle(kaynak);
  }

  String _dosyaUzantisi(String dosyaAdi) {
    final uzanti = dosyaAdi.split('.').last.toLowerCase();
    if (uzanti == 'png') return 'png';
    if (uzanti == 'webp') return 'webp';
    return 'jpg';
  }

  String _mimeType(String uzanti) {
    switch (uzanti) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  Future<void> _fotoSecVeYukle(ImageSource kaynak) async {
    if (_islemDevamEdiyor) return;
    try {
      XFile? secilenFoto;
      if (kaynak == ImageSource.camera) {
        // Kamera ekranını aç ve çekilen fotoğrafı geri al.
        secilenFoto = await Navigator.of(context).push<XFile>(
          MaterialPageRoute(builder: (context) => const CameraScreen()),
        );
      } else {
        // Galeriden fotoğraf seç.
        secilenFoto = await _imagePicker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
          maxWidth: 1920,
        );
      }
      if (secilenFoto == null || !mounted) return;
      final Uint8List fotoBytes = await secilenFoto.readAsBytes();
      if (fotoBytes.length > _maxDosyaBoyutu) {
        _mesajGoster('Fotoğraf boyutu 5 MB sınırını aşıyor.', hata: true);
        return;
      }
      final userId = _userId;
      final konumId = _konumId;
      if (userId == null || konumId == null) {
        _mesajGoster('Kullanıcı veya konum bilgisi bulunamadı.', hata: true);
        return;
      }
      if (_fotograflar.length >= _maxFotoSayisi) {
        _mesajGoster('Bir konuma en fazla 5 fotoğraf ekleyebilirsin.');
        return;
      }
      setState(() {
        _islemDevamEdiyor = true;
      });
      final uzanti = _dosyaUzantisi(secilenFoto.name);
      final dosyaAdi = '${DateTime.now().microsecondsSinceEpoch}.$uzanti';
      final dosyaYolu = '$userId/$konumId/$dosyaAdi';
      try {
        await _locationsController.addLocationPhoto(
          locationId: konumId,
          bucket: _bucket,
          path: dosyaYolu,
          bytes: fotoBytes,
          contentType: _mimeType(uzanti),
        );
        await _fotograflariGetir();
        _mesajGoster('Fotoğraf başarıyla eklendi.');
      } catch (e) {
        debugPrint('Fotoğraf yükleme hatası: $e');
        _mesajGoster(
          'Fotoğraf eklenemedi. 5 fotoğraf sınırını veya bağlantını kontrol et.',
          hata: true,
        );
      }
    } catch (e) {
      debugPrint('Fotoğraf seçme/çekme hatası: $e');
      _mesajGoster('Fotoğraf alınırken bir hata oluştu.', hata: true);
    } finally {
      if (mounted) {
        setState(() {
          _islemDevamEdiyor = false;
        });
      }
    }
  }

  Future<void> _fotoSil(Map<String, dynamic> foto) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Fotoğrafı Sil'),
          content: const Text('Bu fotoğrafı silmek istediğine emin misin?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Sil', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
    if (onay != true || !mounted) return;
    final userId = _userId;
    final fotoId = foto['id'];
    final dosyaYolu = foto['foto_yolu']?.toString();
    if (userId == null || dosyaYolu == null) return;
    setState(() {
      _islemDevamEdiyor = true;
    });
    try {
      await _locationsController.deletePhoto(
        photoId: fotoId,
        bucket: _bucket,
        path: dosyaYolu,
      );
      await _fotograflariGetir();
      _mesajGoster('Fotoğraf silindi.');
    } catch (e) {
      debugPrint('Fotoğraf silme hatası: $e');
      _mesajGoster('Fotoğraf silinemedi.', hata: true);
    } finally {
      if (mounted) {
        setState(() {
          _islemDevamEdiyor = false;
        });
      }
    }
  }

  void _fotoBuyut(String url) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(12),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              InteractiveViewer(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        height: 250,
                        child: Center(
                          child: Text(
                            'Fotoğraf gösterilemiyor.',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _fotografBolumu() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9E3FC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Konum Fotoğrafları',
                  style: TextStyle(
                    color: _text,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '${_fotograflar.length}/$_maxFotoSayisi',
                style: const TextStyle(
                  color: _primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Bu konuma ait fotoğraflarını ekleyebilirsin.',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          if (_fotograflarYukleniyor)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: _primary),
              ),
            )
          else if (_fotograflar.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 25),
              decoration: BoxDecoration(
                color: _page,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Column(
                children: [
                  Icon(Icons.photo_library_outlined, size: 38, color: _muted),
                  SizedBox(height: 8),
                  Text(
                    'Henüz fotoğraf eklenmemiş.',
                    style: TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _fotograflar.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 9,
                mainAxisSpacing: 9,
              ),
              itemBuilder: (context, index) {
                final foto = _fotograflar[index];
                final url = foto['signed_url']?.toString() ?? '';
                return GestureDetector(
                  onTap: () => _fotoBuyut(url),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.network(
                          url,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: _page,
                              child: const Icon(
                                Icons.broken_image_outlined,
                                color: _muted,
                              ),
                            );
                          },
                        ),
                      ),
                      Positioned(
                        right: 4,
                        top: 4,
                        child: GestureDetector(
                          onTap: () => _fotoSil(foto),
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed:
                  _islemDevamEdiyor ||
                      _fotograflarYukleniyor ||
                      _fotograflar.length >= _maxFotoSayisi
                  ? null
                  : _fotoKaynakSec,
              icon: _islemDevamEdiyor
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_a_photo_outlined),
              label: Text(
                _fotograflar.length >= _maxFotoSayisi
                    ? 'Fotoğraf Sınırına Ulaşıldı'
                    : 'Fotoğraf Ekle',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: _primary,
                side: const BorderSide(color: _primary),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _haritaOnizlemesi({
    required String baslik,
    required bool koordinatGecerli,
    required double? enlem,
    required double? boylam,
  }) {
    return Container(
      height: 200,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFEDE9FF),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: const Color(0xFFE9E3FC)),
      ),
      child: koordinatGecerli
          ? Stack(
              children: [
                Positioned.fill(
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(enlem!, boylam!),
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
                            point: LatLng(enlem, boylam),
                            width: 55,
                            height: 55,
                            child: const Icon(
                              Icons.location_pin,
                              color: _primary,
                              size: 48,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _haritayiAc,
                    child: const SizedBox.expand(),
                  ),
                ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: _primary,
                            size: 17,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            baslik,
                            style: const TextStyle(
                              color: _text,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: IgnorePointer(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.open_in_full_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Haritayı Aç',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map_outlined, color: _primary, size: 40),
                  SizedBox(height: 8),
                  Text(
                    'Harita önizlemesi gösterilemiyor.',
                    style: TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _bilgiKarti({
    required IconData icon,
    required String baslik,
    required String deger,
    bool kopyalanabilir = false,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9E3FC)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _primary, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  style: const TextStyle(
                    fontSize: 11,
                    color: _muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  deger.isEmpty ? 'Bilgi bulunamadı.' : deger,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: _text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (kopyalanabilir && deger.isNotEmpty)
            IconButton(
              tooltip: 'Kopyala',
              onPressed: () => _kopyala(deger),
              icon: const Icon(Icons.copy_rounded, color: _primary, size: 19),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ad = widget.konum['konum_adi']?.toString().trim();
    final baslik = (ad == null || ad.isEmpty) ? 'İsimsiz Konum' : ad;
    final adres = widget.konum['adres']?.toString().trim() ?? '';
    final kategori = widget.konum['kategori']?.toString() ?? 'Diğer';
    final adresAlanlari = <Map<String, String>>[
      {'baslik': 'İl', 'anahtar': 'il'},
      {'baslik': 'İlçe', 'anahtar': 'ilce'},
      {'baslik': 'Mahalle', 'anahtar': 'mahalle'},
      {'baslik': 'Cadde', 'anahtar': 'cadde'},
      {'baslik': 'Sokak', 'anahtar': 'sokak'},
      {'baslik': 'Bina No', 'anahtar': 'bina_no'},
      {'baslik': 'Daire No', 'anahtar': 'daire_no'},
      {'baslik': 'Posta Kodu', 'anahtar': 'posta_kodu'},
      {'baslik': 'Adres Tarifi', 'anahtar': 'adres_tarifi'},
    ];
    final yapilandirilmisAdresVar = adresAlanlari.any(
      (alan) =>
          (widget.konum[alan['anahtar']]?.toString().trim() ?? '').isNotEmpty,
    );
    final enlem = double.tryParse(widget.konum['enlem']?.toString() ?? '');
    final boylam = double.tryParse(widget.konum['boylam']?.toString() ?? '');
    final koordinatGecerli =
        enlem != null &&
        boylam != null &&
        enlem.isFinite &&
        boylam.isFinite &&
        enlem >= -90 &&
        enlem <= 90 &&
        boylam >= -180 &&
        boylam <= 180;
    final enlemMetni = koordinatGecerli ? enlem.toString() : '';
    final boylamMetni = koordinatGecerli ? boylam.toString() : '';
    return Scaffold(
      backgroundColor: _page,
      appBar: AppBar(
        backgroundColor: _page,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Konum Detayları',
          style: TextStyle(
            color: _text,
            fontWeight: FontWeight.w900,
            fontSize: 19,
          ),
        ),
        iconTheme: const IconThemeData(color: _text),
        actions: [
          if (_duzenlemeModu) ...[
            IconButton(
              tooltip: 'İptal',
              onPressed: _islemDevamEdiyor ? null : _duzenlemeyiIptalEt,
              icon: const Icon(Icons.close_rounded, color: _muted),
            ),
            IconButton(
              tooltip: 'Kaydet',
              onPressed: _islemDevamEdiyor ? null : _konumBilgileriniKaydet,
              icon: _islemDevamEdiyor
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _primary,
                      ),
                    )
                  : const Icon(Icons.check_rounded, color: _primary),
            ),
          ] else
            IconButton(
              tooltip: 'Konum bilgilerini düzenle',
              onPressed: _duzenlemeyiBaslat,
              icon: const Icon(Icons.edit_outlined, color: _primary),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _haritaOnizlemesi(
              baslik: baslik,
              koordinatGecerli: koordinatGecerli,
              enlem: enlem,
              boylam: boylam,
            ),
            const SizedBox(height: 24),
            const Text(
              'Konum Bilgileri',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: _text,
              ),
            ),
            const SizedBox(height: 14),
            if (_duzenlemeModu) ...[
              _duzenlemeAlani(
                icon: Icons.label_outline_rounded,
                baslik: 'Konum Adı',
                controller: _konumAdiController,
              ),
              _kategoriSecici(),
              _adresBilgileriBolumu(
                duzenleme: true,
                yapilandirilmisAdresVar: yapilandirilmisAdresVar,
                adres: adres,
                adresAlanlari: adresAlanlari,
              ),
            ] else ...[
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 13),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: const Color(0xFFE9E3FC)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.category_outlined, color: _primary),
                    const SizedBox(width: 12),
                    const Text(
                      'Kategori',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _kategoriRengi(kategori).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        kategori,
                        style: TextStyle(
                          color: _kategoriRengi(kategori),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _adresBilgileriBolumu(
                duzenleme: false,
                yapilandirilmisAdresVar: yapilandirilmisAdresVar,
                adres: adres,
                adresAlanlari: adresAlanlari,
              ),
            ],
            _bilgiKarti(
              icon: Icons.my_location_rounded,
              baslik: 'Enlem',
              deger: enlemMetni,
              kopyalanabilir: true,
            ),
            _bilgiKarti(
              icon: Icons.explore_outlined,
              baslik: 'Boylam',
              deger: boylamMetni,
              kopyalanabilir: true,
            ),
            _bilgiKarti(
              icon: Icons.calendar_today_outlined,
              baslik: 'Kaydedilme Tarihi',
              deger: _tarihFormatla(widget.konum['created_at']),
            ),
            const SizedBox(height: 10),
            _fotografBolumu(),
          ],
        ),
      ),
    );
  }
}
