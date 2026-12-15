import '../../../../core/errors/app_exception.dart';

import 'package:flutter/material.dart';

import '../../../../core/di/auth_dependencies.dart';

import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import 'location_detail_screen.dart';

import '../../../../core/di/locations_dependencies.dart';
import '../controllers/saved_locations_controller.dart';

class SavedLocationsScreen extends StatefulWidget {
  final ValueChanged<LatLng>? onLocationSelected;

  const SavedLocationsScreen({super.key, this.onLocationSelected});

  @override
  State<SavedLocationsScreen> createState() => _SavedLocationsScreenState();
}

class _SavedLocationsScreenState extends State<SavedLocationsScreen> {
  static const Color _primary = Color(0xFF5140E8);
  static const Color _purple = Color(0xFF8063F5);
  static const Color _page = Color(0xFFF5F2FF);
  static const Color _text = Color(0xFF171632);
  static const Color _muted = Color(0xFF65617F);
  static const Color _border = Color(0xFFE9E3FC);

  late final SavedLocationsController _controller;
  bool _isLoading = true;
  bool _isDeleting = false;

  String? _errorMessage;

  List<Map<String, dynamic>> _locations = [];

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  String _selectedCategory = 'Tümü';
  String _selectedSort = 'En yeni';
  bool _onlyFavorites = false;
  static const List<String> _categories = [
    'Tümü',
    'Ev',
    'İş',
    'Okul',
    'Restoran',
    'Seyahat',
    'Alışveriş',
    'Sağlık',
    'Diğer',
  ];

  static const List<String> _sortOptions = [
    'En yeni',
    'En eski',
    'İsme göre A-Z',
  ];

  @override
  void initState() {
    super.initState();

    _controller = LocationsDependencies.createSavedLocationsController();
    _konumlariGetir();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // KAYITLI KONUM BİLGİLERİNİ GETİR
  // --------------------------------------------------

  Future<void> _konumlariGetir() async {
    final kullanici = AuthDependencies.createGetCurrentUserUseCase()();

    if (kullanici == null) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Oturum açmanız gerekiyor.';
      });

      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final sonuc = await _controller.getSavedLocations();

      if (!mounted) return;

      setState(() {
        _locations = sonuc;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Konumlar yüklenirken bir sorun oluştu.';
      });
    }
  }

  // --------------------------------------------------
  // TARİH FORMATLA
  // --------------------------------------------------

  String _tarihFormatla(dynamic deger) {
    if (deger == null) return '';

    final tarih = DateTime.tryParse(deger.toString());

    if (tarih == null) return '';

    final yerel = tarih.toLocal();

    return '${yerel.day.toString().padLeft(2, '0')}.'
        '${yerel.month.toString().padLeft(2, '0')}.'
        '${yerel.year}';
  }

  // --------------------------------------------------
  // GERİ BİLDİRİM
  // --------------------------------------------------

  void _mesajGoster(String mesaj, {bool hata = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(mesaj),
          behavior: SnackBarBehavior.floating,
          backgroundColor: hata ? Colors.red.shade700 : _text,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  // --------------------------------------------------
  // FAVORİ DURUMUNU DEĞİŞTİR
  // --------------------------------------------------

  Future<void> _favoriDurumunuDegistir(Map<String, dynamic> konum) async {
    final kullanici = AuthDependencies.createGetCurrentUserUseCase()();

    if (kullanici == null || konum['id'] == null) {
      _mesajGoster('Oturum açmanız gerekiyor.', hata: true);
      return;
    }

    final mevcutDurum = konum['is_favorite'] == true;
    final yeniDurum = !mevcutDurum;

    setState(() {
      konum['is_favorite'] = yeniDurum;
    });

    try {
      await _controller.toggleFavorite(
        locationId: konum['id'],
        isFavorite: yeniDurum,
      );

      if (!mounted) return;

      _mesajGoster(
        yeniDurum ? 'Favorilere eklendi.' : 'Favorilerden çıkarıldı.',
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        konum['is_favorite'] = mevcutDurum;
      });

      _mesajGoster('Favori durumu güncellenemedi.', hata: true);
    }
  }

  // --------------------------------------------------
  // KONUM SİL
  // --------------------------------------------------

  Future<void> _konumuSil(Map<String, dynamic> konum) async {
    if (_isDeleting || konum['id'] == null) return;

    final kullanici = AuthDependencies.createGetCurrentUserUseCase()();

    if (kullanici == null) {
      _mesajGoster('Oturum açmanız gerekiyor.', hata: true);
      return;
    }

    final ad = konum['konum_adi']?.toString().trim();

    final baslik = ad == null || ad.isEmpty ? 'Bu konumu' : '"$ad" konumunu';

    final onay = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEEEE),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red,
                    size: 29,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Konum silinsin mi?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _text,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  '$baslik silmek istediğinden emin misin? '
                  'Bu işlem geri alınamaz.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, false);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _muted,
                          side: const BorderSide(color: _border),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text('Vazgeç'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext, true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: const Text('Evet, sil'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (onay != true || !mounted) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await _controller.deleteLocation(locationId: konum['id']);

      if (!mounted) return;

      setState(() {
        _locations.removeWhere((item) => item['id'] == konum['id']);
        _isDeleting = false;
      });

      _mesajGoster('Konum silindi.');
    } on AppException catch (e) {
      if (!mounted) return;

      setState(() {
        _isDeleting = false;
      });

      _mesajGoster('Konum silinemedi: ${e.message}', hata: true);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isDeleting = false;
      });

      _mesajGoster('Konum silinemedi. Tekrar deneyin.', hata: true);
    }
  }

  // --------------------------------------------------
  // ARAMA
  // --------------------------------------------------

  List<Map<String, dynamic>> get _filtrelenmisKonumlar {
    final sorgu = _searchQuery.trim().toLowerCase();

    final sonuc = _locations.where((konum) {
      final ad = konum['konum_adi']?.toString().toLowerCase() ?? '';

      final adres = konum['adres']?.toString().toLowerCase() ?? '';

      final kategori = konum['kategori']?.toString() ?? 'Diğer';

      final aramayaUygun =
          sorgu.isEmpty || ad.contains(sorgu) || adres.contains(sorgu);

      final kategoriyeUygun =
          _selectedCategory == 'Tümü' || kategori == _selectedCategory;

      final favoriyeUygun = !_onlyFavorites || konum['is_favorite'] == true;

      return aramayaUygun && kategoriyeUygun && favoriyeUygun;
    }).toList();

    switch (_selectedSort) {
      case 'En eski':
        sonuc.sort((a, b) {
          final tarihA =
              DateTime.tryParse(a['created_at']?.toString() ?? '') ??
              DateTime(1970);
          final tarihB =
              DateTime.tryParse(b['created_at']?.toString() ?? '') ??
              DateTime(1970);

          return tarihA.compareTo(tarihB);
        });
        break;

      case 'İsme göre A-Z':
        sonuc.sort((a, b) {
          final adA = a['konum_adi']?.toString().toLowerCase() ?? '';
          final adB = b['konum_adi']?.toString().toLowerCase() ?? '';

          return adA.compareTo(adB);
        });
        break;

      case 'En yeni':
      default:
        sonuc.sort((a, b) {
          final tarihA =
              DateTime.tryParse(a['created_at']?.toString() ?? '') ??
              DateTime(1970);
          final tarihB =
              DateTime.tryParse(b['created_at']?.toString() ?? '') ??
              DateTime(1970);

          return tarihB.compareTo(tarihA);
        });
    }

    return sonuc;
  }

  // --------------------------------------------------
  // HARİTADA KONUMU GÖSTER
  // --------------------------------------------------

  void _kayitliKonumuSec(Map<String, dynamic> konum) {
    final enlem = double.tryParse(konum['enlem']?.toString() ?? '');

    final boylam = double.tryParse(konum['boylam']?.toString() ?? '');

    if (enlem == null ||
        boylam == null ||
        !enlem.isFinite ||
        !boylam.isFinite ||
        enlem < -90 ||
        enlem > 90 ||
        boylam < -180 ||
        boylam > 180) {
      _mesajGoster('Konum koordinatları geçersiz.', hata: true);
      return;
    }

    widget.onLocationSelected?.call(LatLng(enlem, boylam));
  }

  // --------------------------------------------------
  // DETAY EKRANI
  // --------------------------------------------------

  void _konumDetaylariniAc(Map<String, dynamic> konum) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LocationDetailScreen(
          konum: konum,
          onShowOnMap: () {
            _kayitliKonumuSec(konum);
          },
        ),
      ),
    ).then((_) {
      if (mounted) {
        _konumlariGetir();
      }
    });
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

  // --------------------------------------------------
  // KONUM KARTI
  // --------------------------------------------------

  Widget _konumKarti(Map<String, dynamic> konum, int index) {
    final ad = konum['konum_adi']?.toString().trim();

    final baslik = ad == null || ad.isEmpty ? 'Konum ${index + 1}' : ad;

    final adres = konum['adres']?.toString().trim();

    final enlem = konum['enlem']?.toString() ?? '';
    final boylam = konum['boylam']?.toString() ?? '';

    final koordinatVar =
        double.tryParse(enlem) != null && double.tryParse(boylam) != null;

    final tarih = _tarihFormatla(konum['created_at']);

    final kategori = konum['kategori']?.toString().trim().isNotEmpty == true
        ? konum['kategori'].toString().trim()
        : 'Diğer';

    final kategoriRengi = _kategoriRengi(kategori);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BAŞLIK
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDE9FF),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: _primary,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        baslik,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _text,
                          height: 1.25,
                        ),
                      ),

                      // KATEGORİ ETİKETİ
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: kategoriRengi.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            kategori,
                            style: TextStyle(
                              color: kategoriRengi,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),

                      if (tarih.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              size: 11,
                              color: _muted,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              tarih,
                              style: const TextStyle(
                                fontSize: 11,
                                color: _muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                IconButton(
                  onPressed: () => _favoriDurumunuDegistir(konum),
                  tooltip: konum['is_favorite'] == true
                      ? 'Favorilerden çıkar'
                      : 'Favorilere ekle',
                  icon: Icon(
                    konum['is_favorite'] == true
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: konum['is_favorite'] == true
                        ? const Color(0xFF8063F5)
                        : const Color(0xFFB8B2CC),
                    size: 25,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Diğer işlemler',
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onSelected: (value) {
                    if (value == 'delete') {
                      _konumuSil(konum);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.red,
                            size: 19,
                          ),
                          SizedBox(width: 9),
                          Text(
                            'Konumu sil',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ],
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: _muted,
                    size: 21,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ADRES
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F6FF),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.near_me_outlined, color: _primary, size: 17),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      adres == null || adres.isEmpty
                          ? 'Adres bilgisi bulunamadı.'
                          : adres,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _text,
                        fontSize: 12,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // KOORDİNATLAR
            if (koordinatVar) _koordinatAlani(enlem, boylam),

            const SizedBox(height: 12),

            // İŞLEM BUTONLARI
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _konumDetaylariniAc(konum),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primary,
                      side: const BorderSide(color: Color(0xFFDCD5FA)),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      minimumSize: const Size(0, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.description_outlined, size: 17),
                        SizedBox(width: 6),
                        Text(
                          'Detaylar',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _kayitliKonumuSec(konum),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      minimumSize: const Size(0, 42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.map_outlined, size: 17),
                        SizedBox(width: 6),
                        Text(
                          'Haritada göster',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // KOORDİNAT ALANI
  // --------------------------------------------------

  Widget _koordinatAlani(String enlem, String boylam) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        colorScheme: Theme.of(context).colorScheme.copyWith(primary: _primary),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 2),
        childrenPadding: const EdgeInsets.only(left: 4, right: 4, bottom: 8),
        visualDensity: const VisualDensity(horizontal: -2, vertical: -3),
        minTileHeight: 38,
        leading: const Icon(
          Icons.my_location_outlined,
          color: _primary,
          size: 18,
        ),
        title: const Text(
          'Koordinatlar',
          style: TextStyle(
            fontSize: 12,
            color: _muted,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _koordinatSatiri('Enlem', enlem),
                const Divider(height: 12, color: _border),
                _koordinatSatiri('Boylam', boylam),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // KOORDİNAT SATIRI
  // --------------------------------------------------

  Widget _koordinatSatiri(String baslik, String deger) {
    return Row(
      children: [
        SizedBox(
          width: 55,
          child: Text(
            baslik,
            style: const TextStyle(
              fontSize: 12,
              color: _muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            deger,
            style: const TextStyle(
              fontSize: 12,
              color: _text,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: deger));

            if (!mounted) return;

            _mesajGoster('$baslik kopyalandı.');
          },
          tooltip: 'Kopyala',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.copy_rounded, color: _primary, size: 17),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // ARAMA ALANI
  // --------------------------------------------------

  Widget _aramaAlani() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Konum adı veya adres ara',
        hintStyle: const TextStyle(color: Color(0xFF9994AA), fontSize: 13),
        prefixIcon: const Icon(Icons.search_rounded, color: _primary, size: 21),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Aramayı temizle',
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close_rounded, color: _muted),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _purple, width: 1.2),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // KATEGORİ VE SIRALAMA FİLTRELERİ
  // --------------------------------------------------

  Widget _filtreVeSiralamaAlani() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Kategori',
                prefixIcon: const Icon(
                  Icons.category_outlined,
                  color: _primary,
                  size: 19,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _purple),
                ),
              ),
              style: const TextStyle(color: _text, fontSize: 12),
              items: _categories.map((kategori) {
                return DropdownMenuItem<String>(
                  value: kategori,
                  child: Text(kategori, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _selectedCategory = value;
                });
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: _selectedSort,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Sıralama',
                prefixIcon: const Icon(
                  Icons.sort_rounded,
                  color: _primary,
                  size: 19,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _purple),
                ),
              ),
              style: const TextStyle(color: _text, fontSize: 12),
              items: _sortOptions.map((secenek) {
                return DropdownMenuItem<String>(
                  value: secenek,
                  child: Text(secenek, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  _selectedSort = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _favoriFiltresi() {
    return Align(
      alignment: Alignment.centerLeft,
      child: FilterChip(
        selected: _onlyFavorites,
        onSelected: (value) {
          setState(() {
            _onlyFavorites = value;
          });
        },
        selectedColor: const Color(0xFFEDE9FF),
        backgroundColor: Colors.white,
        checkmarkColor: const Color(0xFF8063F5),
        side: const BorderSide(color: Color(0xFFE9E3FC)),
        avatar: Icon(
          Icons.star_rounded,
          size: 19,
          color: _onlyFavorites
              ? const Color(0xFF8063F5)
              : const Color(0xFFB8B2CC),
        ),
        label: Text(
          'Sadece favorilerim',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _onlyFavorites ? const Color(0xFF8063F5) : _muted,
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BOŞ LİSTE
  // --------------------------------------------------

  Widget _bosListeGorunumu() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 35),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FF),
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Icon(
                Icons.bookmark_border_rounded,
                color: _primary,
                size: 42,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Henüz kayıtlı konumun yok',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: _text,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Haritadan istediğin noktayı seçip '
              'kaydedebilirsin. Kaydettiğin konumlar '
              'burada görünür.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: _muted, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ARAMA SONUCU BULUNAMADI
  // --------------------------------------------------

  Widget _aramaSonucuYok() {
    final favoriFiltresiAktif = _onlyFavorites;

    final baslik = favoriFiltresiAktif
        ? 'Favori konum bulunamadı'
        : 'Sonuç bulunamadı';

    final aciklama = favoriFiltresiAktif
        ? 'Henüz favorilerine eklediğin bir konum yok '
              'veya seçtiğin filtrelere uygun favori bulunamadı.'
        : 'Arama kelimeni veya seçtiğin filtreleri '
              'kontrol edip tekrar deneyebilirsin.';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 25),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FF),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              favoriFiltresiAktif
                  ? Icons.star_border_rounded
                  : Icons.search_off_rounded,
              size: 40,
              color: _purple,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            baslik,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _text,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            aciklama,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 15),
          TextButton(
            onPressed: () {
              _searchController.clear();

              setState(() {
                _searchQuery = '';
                _selectedCategory = 'Tümü';
                _onlyFavorites = false;
              });
            },
            child: const Text(
              'Filtreleri temizle',
              style: TextStyle(color: _primary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // HATA EKRANI
  // --------------------------------------------------

  Widget _hataEkrani() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEEE),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: Colors.redAccent,
                size: 36,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Konumlar yüklenemedi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Beklenmeyen bir sorun oluştu.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: _muted, height: 1.5),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _konumlariGetir,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar dene'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // ANA EKRAN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final filtrelenmis = _filtrelenmisKonumlar;

    return Scaffold(
      backgroundColor: _page,

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: _page,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 62,
        titleSpacing: 0,
        title: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Konumlarım',
                      style: TextStyle(
                        color: _text,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_locations.length} konum',
                      style: const TextStyle(
                        color: _primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _isLoading ? null : _konumlariGetir,
                    tooltip: 'Konumları yenile',
                    icon: const Icon(Icons.refresh_rounded, color: _primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      body: SafeArea(
        top: false,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: _primary))
            : _errorMessage != null
            ? _hataEkrani()
            : RefreshIndicator(
                color: _primary,
                onRefresh: _konumlariGetir,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: ListView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
                      children: [
                        _aramaAlani(),

                        const SizedBox(height: 12),

                        _filtreVeSiralamaAlani(),
                        const SizedBox(height: 10),
                        _favoriFiltresi(),

                        const SizedBox(height: 16),

                        if (_locations.isEmpty)
                          SizedBox(height: 420, child: _bosListeGorunumu())
                        else if (filtrelenmis.isEmpty)
                          _aramaSonucuYok()
                        else
                          ...filtrelenmis.asMap().entries.map((entry) {
                            return _konumKarti(
                              entry.value,
                              _locations.indexOf(entry.value),
                            );
                          }),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
