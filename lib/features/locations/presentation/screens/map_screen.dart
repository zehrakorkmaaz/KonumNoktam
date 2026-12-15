import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/di/auth_dependencies.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_animations/flutter_map_animations.dart';

import '../../../../core/di/locations_dependencies.dart';
import 'location_detail_screen.dart';
import 'address_form_screen.dart';
import '../../data/services/device_location_service.dart';

class MapScreen extends StatefulWidget {
  final LatLng? selectedLocation;
  const MapScreen({super.key, this.selectedLocation});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  final _locationsController =
    LocationsDependencies.createLocationOperationsController();
  final _geocoding = LocationsDependencies.createGeocodingUseCase();
  final _deviceLocationService =
    LocationsDependencies.createDeviceLocationService();
  static const Color _primary = Color(0xFF5140E8);
  static const Color _purple = Color(0xFF8063F5);
  static const Color _page = Color(0xFFF5F2FF);
  static const Color _text = Color(0xFF171632);
  static const Color _muted = Color(0xFF65617F);
  late final AnimatedMapController _mapController;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  static const LatLng _turkeyCenter = LatLng(39.0, 35.0);
  List<Map<String, dynamic>> _kayitliKonumlar = [];
  Map<String, Map<String, dynamic>> _konumFotoBilgileri = {};
  LatLng? _selectedLocation;
  Map<String, dynamic>? _addressDetails;
  Map<String, dynamic>? _onizlemeKonumu;
  bool _isSearchingAddress = false;
  bool _isLoadingAddress = false;
  Timer? _adresAramaTimer;
  int _adresAramaIstekNo = 0;
  // Adres aramasında dönen alternatif sonuçlar.
  List<Map<String, dynamic>> _adresAramaSonuclari = [];
  String? _adresAramaMesaji;
  bool _haritaHazir = false;
  bool _otomatikOdaklamaYapildi = false;
  // Seçilen konum kayıtlıysa ayrıca mor imleç gösterilmez.
  bool _seciliKonumKayitli = false;
  int _addressRequestId = 0;
  // Haritanın mevcut yakınlaştırma seviyesi.
  double _currentZoom = 5.5;
  // Küme işaretlerinin birbirinden ayrılma mesafesi.
  static const double _clusterDistance = 75;
  @override
  void initState() {
    super.initState();
    _mapController = AnimatedMapController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
    );
    _kayitliKonumlariGetir();
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedLocation != null &&
        widget.selectedLocation != oldWidget.selectedLocation) {
      final yeniKonum = widget.selectedLocation!;
      _seciliKonumKayitli = true;
      _otomatikOdaklamaYapildi = true;
      _kayitliKonumlariGetir();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _mapController.mapController.move(yeniKonum, 16);
        _adresiBul(yeniKonum, kayitliKonum: true);
      });
    }
  }

  @override
  void dispose() {
    _adresAramaTimer?.cancel();
    _adresAramaIstekNo++;
    _searchFocusNode.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // KAYITLI KONUM VE FOTOĞRAFLARI GETİR
  Future<void> _kayitliKonumlariGetir() async {
    final kullanici = AuthDependencies.createGetCurrentUserUseCase()();
    if (kullanici == null) {
      if (!mounted) return;
      setState(() {
        _kayitliKonumlar = [];
        _konumFotoBilgileri = {};
      });
      return;
    }
    try {
      final sonuc = await _locationsController.getMapLocations();
      final List<Map<String, dynamic>> gecerliKonumlar = [];
      for (final item in sonuc) {
        final enlem = double.tryParse(item['enlem']?.toString() ?? '');
        final boylam = double.tryParse(item['boylam']?.toString() ?? '');
        if (enlem == null ||
            boylam == null ||
            !enlem.isFinite ||
            !boylam.isFinite ||
            enlem < -90 ||
            enlem > 90 ||
            boylam < -180 ||
            boylam > 180) {
          continue;
        }
        gecerliKonumlar.add(Map<String, dynamic>.from(item));
      }
      final konumIdleri = gecerliKonumlar
          .map((konum) => konum['id'])
          .where((id) => id != null)
          .toList();
      final Map<String, Map<String, dynamic>> fotoBilgileri = {};
      if (konumIdleri.isNotEmpty) {
        final fotoSonuclari = await _locationsController.getMapPhotos(
          konumIdleri,
        );
        final Map<String, List<Map<String, dynamic>>> gruplar = {};
        for (final item in fotoSonuclari) {
          final foto = Map<String, dynamic>.from(item);
          final konumId = foto['konum_id'].toString();
          gruplar.putIfAbsent(konumId, () => []);
          gruplar[konumId]!.add(foto);
        }
        for (final entry in gruplar.entries) {
          final ilkFoto = entry.value.first;
          final fotoYolu = ilkFoto['foto_yolu']?.toString();
          if (fotoYolu == null || fotoYolu.isEmpty) {
            continue;
          }
          try {
            final signedUrl = ilkFoto['signed_url']?.toString();
            if (signedUrl == null || signedUrl.isEmpty) continue;
            fotoBilgileri[entry.key] = {
              'signed_url': signedUrl,
              'foto_sayisi': entry.value.length,
            };
          } catch (e) {
            debugPrint('Konum fotoğrafı yüklenemedi: $e');
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _kayitliKonumlar = gecerliKonumlar;
        _konumFotoBilgileri = fotoBilgileri;
      });
      _kayitliKonumlaraOdaklan();
    } catch (e) {
      debugPrint('Kayıtlı konumlar getirilemedi: $e');
      if (mounted) {
        _mesajGoster('Kayıtlı konumlar haritaya yüklenemedi.');
      }
    }
  }

  // KAYITLI KONUM BÖLGESİNE OTOMATİK YAKINLAŞ
  void _kayitliKonumlaraOdaklan() {
    if (!_haritaHazir || _otomatikOdaklamaYapildi || _kayitliKonumlar.isEmpty) {
      return;
    }
    final noktalar = <LatLng>[];
    for (final konum in _kayitliKonumlar) {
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
        continue;
      }
      noktalar.add(LatLng(enlem, boylam));
    }
    if (noktalar.isEmpty) return;
    _otomatikOdaklamaYapildi = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (noktalar.length == 1) {
        _mapController.mapController.move(noktalar.first, 14);
        return;
      }
      final sinirlar = LatLngBounds.fromPoints(noktalar);
      _mapController.mapController.fitCamera(
        CameraFit.bounds(
          bounds: sinirlar,
          padding: const EdgeInsets.fromLTRB(65, 175, 65, 260),
          maxZoom: 14,
        ),
      );
    });
  }

  // MERCATOR PROJEKSİYONU İLE EKRAN KOORDİNATI HESAPLA
  Offset _ekranKoordinati(LatLng konum, double zoom) {
    const double tileSize = 256;
    final worldSize = tileSize * math.pow(2, zoom);
    final latitude = konum.latitude.clamp(-85.05112878, 85.05112878);
    final longitude = konum.longitude;
    final sinLatitude = math.sin(latitude * math.pi / 180);
    final x = (longitude + 180) / 360 * worldSize;
    final y =
        (0.5 -
            math.log((1 + sinLatitude) / (1 - sinLatitude)) / (4 * math.pi)) *
        worldSize;
    return Offset(x, y);
  }

  // KONUM GRUPLARINI OLUŞTUR
  List<List<Map<String, dynamic>>> _konumGruplariniOlustur() {
    final konumlar = _kayitliKonumlar;
    if (konumlar.isEmpty) return [];
    final noktalar = <LatLng>[];
    for (final konum in konumlar) {
      final enlem = double.tryParse(konum['enlem']?.toString() ?? '');
      final boylam = double.tryParse(konum['boylam']?.toString() ?? '');
      if (enlem == null || boylam == null) {
        noktalar.add(const LatLng(0, 0));
      } else {
        noktalar.add(LatLng(enlem, boylam));
      }
    }
    final koordinatlar = noktalar
        .map((konum) => _ekranKoordinati(konum, _currentZoom))
        .toList();
    final parent = List<int>.generate(konumlar.length, (index) => index);
    int find(int index) {
      if (parent[index] != index) {
        parent[index] = find(parent[index]);
      }
      return parent[index];
    }

    void unite(int a, int b) {
      final rootA = find(a);
      final rootB = find(b);
      if (rootA != rootB) {
        parent[rootB] = rootA;
      }
    }

    for (int i = 0; i < koordinatlar.length; i++) {
      for (int j = i + 1; j < koordinatlar.length; j++) {
        final farkX = koordinatlar[i].dx - koordinatlar[j].dx;
        final farkY = koordinatlar[i].dy - koordinatlar[j].dy;
        final mesafe = math.sqrt(farkX * farkX + farkY * farkY);
        if (mesafe <= _clusterDistance) {
          unite(i, j);
        }
      }
    }
    final Map<int, List<Map<String, dynamic>>> gruplar = {};
    for (int i = 0; i < konumlar.length; i++) {
      final root = find(i);
      gruplar.putIfAbsent(root, () => []);
      gruplar[root]!.add(konumlar[i]);
    }
    return gruplar.values.toList();
  }

  // KÜME MERKEZİNİ HESAPLA
  LatLng _kumeMerkeziniBul(List<Map<String, dynamic>> grup) {
    double toplamEnlem = 0;
    double toplamBoylam = 0;
    for (final konum in grup) {
      toplamEnlem += double.parse(konum['enlem'].toString());
      toplamBoylam += double.parse(konum['boylam'].toString());
    }
    return LatLng(toplamEnlem / grup.length, toplamBoylam / grup.length);
  }

  // KÜME İŞARETİ
  Widget _kumeIsareti(List<Map<String, dynamic>> grup) {
    final adet = grup.length;
    return GestureDetector(
      onTap: () {
        // Doğrudan tıklanan kümeyi kullan.
        final merkez = _kumeMerkeziniBul(grup);
        final yeniZoom = (_currentZoom + 2.5).clamp(5.5, 18.0).toDouble();
        _mapController.animateTo(
          dest: merkez,
          zoom: yeniZoom,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOutCubic,
        );
      },
      child: SizedBox(
        width: 58,
        height: 58,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Dış katman
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE9E3FF),
                boxShadow: [
                  BoxShadow(
                    color: _primary.withValues(alpha: 0.20),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
            // Orta katman
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFC9B9FF),
              ),
            ),
            // İç katman
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF8069FF), Color(0xFF543BE0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Text(
                  adet.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _konumOnizlemeKarti() {
    final konum = _onizlemeKonumu;
    if (konum == null) return const SizedBox.shrink();
    final konumAdi = konum['konum_adi']?.toString().trim();
    final baslik = konumAdi == null || konumAdi.isEmpty
        ? 'İsimsiz Konum'
        : konumAdi;
    final adres = konum['adres']?.toString().trim();
    final konumId = konum['id'].toString();
    final fotoUrl = _konumFotoBilgileri[konumId]?['signed_url']?.toString();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE9E3FC)),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (fotoUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.network(
                fotoUrl,
                width: 75,
                height: 75,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _fotografsizKonumIkonu();
                },
              ),
            )
          else
            Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.bookmark_rounded,
                color: _primary,
                size: 34,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _text,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  adres == null || adres.isEmpty
                      ? 'Adres bilgisi bulunamadı.'
                      : adres,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () {
                      _konumDetaylariniAc(konum);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Detayları Görüntüle',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() {
                _onizlemeKonumu = null;
              });
            },
            icon: const Icon(Icons.close_rounded, color: _muted),
          ),
        ],
      ),
    );
  }

  // FOTOĞRAFLI KONUM İŞARETİ
  Future<void> _konumDetaylariniAc(Map<String, dynamic> konum) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LocationDetailScreen(
          konum: konum,
          onShowOnMap: () {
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
              _mesajGoster('Konum koordinatları geçersiz.');
              return;
            }
            final hedefKonum = LatLng(enlem, boylam);
            setState(() {
              _seciliKonumKayitli = true;
              _otomatikOdaklamaYapildi = true;
            });
            _mapController.mapController.move(hedefKonum, 16);
            _adresiBul(hedefKonum, kayitliKonum: true);
          },
        ),
      ),
    );
    if (!mounted) return;
    // Detay sayfasından haritaya dönünce
    // önceki konum panellerini temizle.
    setState(() {
      _onizlemeKonumu = null;
      _selectedLocation = null;
      _addressDetails = null;
      _isLoadingAddress = false;
      _seciliKonumKayitli = false;
      _addressRequestId++;
    });
  }

  // Kayıtlı konumun kategorisine göre harita işaretinin rengini belirler.
  Color _kategoriRengi(dynamic kategori) {
    switch (kategori?.toString().trim()) {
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
      case 'Diğer':
      default:
        return const Color(0xFF85819B);
    }
  }

  Widget _konumIsareti(Map<String, dynamic> konum) {
    final konumId = konum['id'].toString();
    final fotoBilgisi = _konumFotoBilgileri[konumId];
    final fotoUrl = fotoBilgisi?['signed_url']?.toString();
    final kategoriRengi = _kategoriRengi(konum['kategori']);
    final konumAdi = konum['konum_adi']?.toString().trim();
    final baslik = konumAdi == null || konumAdi.isEmpty
        ? 'İsimsiz Konum'
        : konumAdi;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 58,
          height: 58,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: kategoriRengi, width: 2),
            boxShadow: [
              BoxShadow(
                color: kategoriRengi.withValues(alpha: 0.22),
                blurRadius: 9,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: fotoUrl != null
                ? Image.network(
                    fotoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _fotografsizKonumIkonu(renk: kategoriRengi);
                    },
                  )
                : _fotografsizKonumIkonu(renk: kategoriRengi),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          constraints: const BoxConstraints(maxWidth: 112),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE9E3FC), width: 0.8),
            boxShadow: [
              BoxShadow(
                color: _primary.withValues(alpha: 0.10),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            baslik,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _text,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _fotografsizKonumIkonu({Color renk = _primary}) {
    return Container(
      color: renk.withValues(alpha: 0.14),
      alignment: Alignment.center,
      child: Icon(Icons.bookmark_rounded, color: renk, size: 29),
    );
  }

  // ADRES BUL
  Future<void> _adresiBul(LatLng konum, {bool kayitliKonum = false}) async {
    final requestId = ++_addressRequestId;
    setState(() {
      // Yeni konum seçildiğinde açık kayıtlı konum
      // önizlemesini kapat.
      _onizlemeKonumu = null;
      _selectedLocation = konum;
      _seciliKonumKayitli = kayitliKonum;
      _addressDetails = null;
      _isLoadingAddress = true;
    });
    try {
      final data = await _geocoding.reverseGeocode(konum);
      if (!mounted || requestId != _addressRequestId) {
        return;
      }
      setState(() {
        _addressDetails = data['address'] as Map<String, dynamic>?;
      });
    } catch (_) {
      if (!mounted || requestId != _addressRequestId) {
        return;
      }
      _mesajGoster('Adres alınamadı. İnternet bağlantınızı kontrol edin.');
    } finally {
      if (mounted && requestId == _addressRequestId) {
        setState(() {
          _isLoadingAddress = false;
        });
      }
    }
  }

  // Kullanıcı yazdıkça aramayı kısa süre bekletip otomatik başlatır.
  // Böylece her harfte ayrı istek gönderilmez.
  void _adresYazildikcaAra(String metin) {
    _adresAramaTimer?.cancel();
    // Yazı değiştiği anda önceki sorguların sonucunu geçersiz kıl.
    _adresAramaIstekNo++;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final sorgu = metin.trim();
    setState(() {
      _adresAramaSonuclari = [];
      _adresAramaMesaji = null;
      _isSearchingAddress = false;
    });
    if (sorgu.length < 3) return;
    _adresAramaTimer = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        _adresiAra();
      }
    });
  }

  // ADRES ARAMA
  // Arama sonuçlarını liste halinde getirir; kullanıcı doğru adresi seçer.
  Future<void> _adresiAra() async {
    final sorgu = _searchController.text.trim();
    if (sorgu.length < 3) return;
    final istekNo = ++_adresAramaIstekNo;
    setState(() {
      _isSearchingAddress = true;
      _adresAramaMesaji = null;
    });
    try {
      final merkez =
          _selectedLocation ?? _mapController.mapController.camera.center;
      List<Map<String, dynamic>> adresler = [];
      try {
        final photonData = await _geocoding.photonSearch(sorgu, merkez);
        final features = photonData['features'] as List<dynamic>? ?? [];
        for (final feature in features) {
          if (feature is! Map<String, dynamic>) continue;
          final properties = feature['properties'] as Map<String, dynamic>?;
          final geometry = feature['geometry'] as Map<String, dynamic>?;
          final coordinates = geometry?['coordinates'] as List<dynamic>?;
          if (properties == null ||
              coordinates == null ||
              coordinates.length < 2) {
            continue;
          }
          final longitude = double.tryParse(coordinates[0].toString());
          final latitude = double.tryParse(coordinates[1].toString());
          if (latitude == null ||
              longitude == null ||
              !latitude.isFinite ||
              !longitude.isFinite ||
              latitude < -90 ||
              latitude > 90 ||
              longitude < -180 ||
              longitude > 180) {
            continue;
          }
          final address = <String, dynamic>{};
          void adresEkle(String alan, dynamic deger) {
            final metin = deger?.toString().trim();
            if (metin != null && metin.isNotEmpty) address[alan] = metin;
          }

          adresEkle('road', properties['street']);
          adresEkle('house_number', properties['housenumber']);
          adresEkle('postcode', properties['postcode']);
          adresEkle(
            'neighbourhood',
            properties['suburb'] ?? properties['locality'],
          );
          adresEkle('district', properties['district']);
          adresEkle('county', properties['county']);
          adresEkle('city', properties['city']);
          adresEkle('state', properties['state']);
          adresEkle('country', properties['country']);
          final parts = <String>[
            for (final field in [
              'name',
              'street',
              'housenumber',
              'city',
              'district',
              'state',
              'country',
            ])
              if (properties[field] != null &&
                  properties[field].toString().trim().isNotEmpty)
                properties[field].toString().trim(),
          ];
          final displayName = parts.toSet().join(', ');
          adresler.add({
            'lat': latitude.toString(),
            'lon': longitude.toString(),
            'display_name': displayName.isEmpty ? 'Adres sonucu' : displayName,
            'address': address,
          });
        }
      } catch (_) {
        debugPrint('Photon yanıt vermedi; yedek adres servisine geçiliyor.');
      }
      if (!mounted || istekNo != _adresAramaIstekNo) return;
      if (adresler.isEmpty) {
        final viewbox = [
          (merkez.longitude - 4.5).toString(),
          (merkez.latitude + 3.5).toString(),
          (merkez.longitude + 4.5).toString(),
          (merkez.latitude - 3.5).toString(),
        ].join(',');
        final results = await _geocoding.nominatimSearch(sorgu, viewbox);
        adresler = results.whereType<Map<String, dynamic>>().toList();
      }
      if (!mounted || istekNo != _adresAramaIstekNo) return;
      setState(() {
        _adresAramaSonuclari = adresler;
        _adresAramaMesaji = adresler.isEmpty
            ? 'Eşleşen adres bulunamadı.'
            : null;
      });
    } catch (e) {
      if (!mounted || istekNo != _adresAramaIstekNo) return;
      setState(() {
        _adresAramaSonuclari = [];
        _adresAramaMesaji =
            'Adres servisine şu anda ulaşılamıyor. Biraz sonra tekrar dene.';
      });
      debugPrint('Adres arama hatası: $e');
    } finally {
      if (mounted && istekNo == _adresAramaIstekNo) {
        setState(() => _isSearchingAddress = false);
      }
    }
  }

  // Listeden seçilen adresi haritada gösterir.
  Future<void> _aramaSonucunuSec(Map<String, dynamic> adresSonucu) async {
    final latitude = double.parse(adresSonucu['lat'].toString());
    final longitude = double.parse(adresSonucu['lon'].toString());
    final konum = LatLng(latitude, longitude);
    // Adres seçildiğinde klavyeyi kapat.
    _searchFocusNode.unfocus();
    _adresAramaTimer?.cancel();
    _adresAramaIstekNo++;
    setState(() {
      _adresAramaSonuclari = [];
      _adresAramaMesaji = null;
      _isSearchingAddress = false;
      _searchController.text =
          adresSonucu['display_name']?.toString() ?? _searchController.text;
    });
    _mapController.mapController.move(konum, 16);
    await _adresiBul(konum);
  }

  // Arama sonuçlarının şehir/ilçe ayrımıyla gösterilmesi.
  String _aramaSonucuAltAdres(Map<String, dynamic> sonuc) {
    final adres = sonuc['address'] as Map<String, dynamic>?;
    if (adres == null) {
      return sonuc['display_name']?.toString() ?? '';
    }
    final parcalar = <String?>[
      adres['neighbourhood']?.toString(),
      adres['suburb']?.toString(),
      adres['city_district']?.toString(),
      adres['town']?.toString(),
      adres['city']?.toString(),
      adres['county']?.toString(),
      adres['state']?.toString(),
    ];
    final temizParcalar = <String>[];
    for (final parca in parcalar) {
      final deger = parca?.trim();
      if (deger != null && deger.isNotEmpty && !temizParcalar.contains(deger)) {
        temizParcalar.add(deger);
      }
    }
    return temizParcalar.join(', ');
  }

  // MEVCUT KONUMU BUL
  // MEVCUT KONUMU BUL
Future<void> _mevcutKonumuBul() async {
  try {
    final sonuc = await _deviceLocationService.getCurrentLocation();

    if (!mounted) return;

    if (sonuc.status == DeviceLocationStatus.serviceDisabled) {
      _mesajGoster('Lütfen konum servisini açın.');
      return;
    }

    if (sonuc.status == DeviceLocationStatus.permissionDenied) {
      _mesajGoster('Konum izni verilmedi.');
      return;
    }

    final konum = sonuc.position;

    if (konum == null) {
      _mesajGoster('Mevcut konum alınamadı.');
      return;
    }

    final secilenKonum = LatLng(konum.latitude, konum.longitude);

    _mapController.mapController.move(secilenKonum, 16);
    await _adresiBul(secilenKonum);
  } catch (e) {
    if (!mounted) return;
    debugPrint('Mevcut konum alınamadı: $e');
    _mesajGoster('Mevcut konum alınamadı.');
  }
}

  // ADRES METNİ
  String _adresMetni() {
    final adres = _addressDetails;
    if (adres == null || adres.isEmpty) {
      return 'Adres bilgisi bulunamadı.';
    }
    final alanlar = [
      adres['house_number'],
      adres['road'],
      adres['pedestrian'],
      adres['neighbourhood'],
      adres['suburb'],
      adres['village'],
      adres['town'],
      adres['city_district'],
      adres['city'],
      adres['county'],
      adres['state'],
      adres['postcode'],
    ];
    final sonuc = <String>[];
    for (final alan in alanlar) {
      if (alan is String &&
          alan.trim().isNotEmpty &&
          !sonuc.contains(alan.trim())) {
        sonuc.add(alan.trim());
      }
    }
    return sonuc.isEmpty ? 'Adres bilgisi bulunamadı.' : sonuc.join(', ');
  }

  // MESAJ GÖSTER
  void _mesajGoster(String mesaj) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _text,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  // KONUMU KAYDETME FORMUNU AÇ
  Future<void> _konumuKaydet() async {
    final konum = _selectedLocation;
    if (AuthDependencies.createGetCurrentUserUseCase()() == null) {
      _mesajGoster('Lütfen önce giriş yapın.');
      return;
    }
    if (konum == null) {
      _mesajGoster('Önce haritadan bir konum seçin.');
      return;
    }
    if (_isLoadingAddress) {
      _mesajGoster('Adres bilgisinin alınmasını bekleyin.');
      return;
    }
    if (_addressDetails == null || _addressDetails!.isEmpty) {
      _mesajGoster('Adres bilgisi alınamadı. Konumu tekrar seçin.');
      return;
    }
    final sonuc = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => AddressFormScreen(
          latitude: konum.latitude,
          longitude: konum.longitude,
          initialAddress: _addressDetails,
        ),
      ),
    );
    if (!mounted) return;
    if (sonuc == true) {
      // Konum kaydedilip haritaya dönüldüğünde arama alanını sıfırla.
      _adresAramaTimer?.cancel();
      _adresAramaIstekNo++;
      _searchFocusNode.unfocus();
      setState(() {
        _searchController.clear();
        _adresAramaSonuclari = [];
        _adresAramaMesaji = null;
        _isSearchingAddress = false;
        _selectedLocation = null;
        _seciliKonumKayitli = false;
        _addressDetails = null;
        _isLoadingAddress = false;
        _addressRequestId++;
      });
      await _kayitliKonumlariGetir();
    }
  }

  // SEÇİMİ TEMİZLE
  void _secimiTemizle() {
    setState(() {
      _selectedLocation = null;
      _seciliKonumKayitli = false;
      _addressDetails = null;
      _isLoadingAddress = false;
      _addressRequestId++;
    });
  }

  // ÜST BAŞLIK
  Widget _ustBaslik() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE9E3FC)),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8069FF), Color(0xFF4433DB)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.map_rounded, color: Colors.white, size: 25),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Konum Seç',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: _text,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Haritadan istediğin noktayı belirle',
                  style: TextStyle(fontSize: 11, color: _muted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.location_on_rounded, size: 15, color: _primary),
                SizedBox(width: 4),
                Text(
                  'Türkiye',
                  style: TextStyle(
                    color: _primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ARAMA ALANINI TEMİZLE
  void _aramaKutusuTemizle() {
    _adresAramaTimer?.cancel();
    _adresAramaIstekNo++;
    setState(() {
      _searchController.clear();
      _adresAramaSonuclari = [];
      _adresAramaMesaji = null;
      _isSearchingAddress = false;
    });
  }

  // ARAMA KUTUSU
  Widget _aramaKutusu() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9E3FC)),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.07),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        textInputAction: TextInputAction.search,
        onChanged: _adresYazildikcaAra,
        onSubmitted: (_) {
          _adresAramaTimer?.cancel();
          _adresiAra();
        },
        decoration: InputDecoration(
          hintText: 'Mahalle, sokak veya cadde ara...',
          hintStyle: const TextStyle(color: Color(0xFF9994AA), fontSize: 13),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: _primary,
            size: 24,
          ),
          suffixIcon: _isSearchingAddress
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _primary,
                    ),
                  ),
                )
              : _searchController.text.trim().isNotEmpty
              ? IconButton(
                  tooltip: 'Aramayı temizle',
                  onPressed: _aramaKutusuTemizle,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: _muted,
                    size: 23,
                  ),
                )
              : IconButton(
                  tooltip: 'Adres ara',
                  onPressed: _adresiAra,
                  icon: Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FF),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: _primary,
                      size: 20,
                    ),
                  ),
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(color: _purple, width: 1.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  // ADRES ARAMA SONUÇ LİSTESİ
  Widget _adresAramaSonuclariWidget() {
    if (_adresAramaSonuclari.isEmpty &&
        _adresAramaMesaji == null &&
        !_isSearchingAddress) {
      return const SizedBox.shrink();
    }
    final bosMesaj = _isSearchingAddress
        ? 'Adresler aranıyor...'
        : _adresAramaMesaji;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      constraints: const BoxConstraints(maxHeight: 280),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9E3FC)),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: bosMesaj != null
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  if (_isSearchingAddress)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _primary,
                      ),
                    )
                  else
                    const Icon(Icons.info_outline, color: _muted, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      bosMesaj,
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: _adresAramaSonuclari.length,
              separatorBuilder: (_, _) => const Divider(
                height: 1,
                indent: 54,
                endIndent: 12,
                color: Color(0xFFF0EDFA),
              ),
              itemBuilder: (context, index) {
                final sonuc = _adresAramaSonuclari[index];
                final tamAdres =
                    sonuc['display_name']?.toString() ?? 'Adres sonucu';
                final altAdres = _aramaSonucuAltAdres(sonuc);
                return Material(
                  color: Colors.white,
                  child: ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: _primary,
                    ),
                    title: Text(
                      tamAdres,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _text,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: altAdres.isEmpty
                        ? null
                        : Text(
                            altAdres,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                    onTap: () => _aramaSonucunuSec(sonuc),
                  ),
                );
              },
            ),
    );
  }

  // GPS BUTONU
  Widget _mevcutKonumButonu() {
    return Material(
      color: Colors.white,
      elevation: 4,
      shadowColor: _primary.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: _mevcutKonumuBul,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE9E3FC)),
          ),
          child: const Icon(
            Icons.my_location_rounded,
            color: _primary,
            size: 25,
          ),
        ),
      ),
    );
  }

  // ALT KONUM PANELİ
  Widget _konumPaneli() {
    final secimVar = _selectedLocation != null;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(27)),
        border: Border.all(color: const Color(0xFFE9E3FC)),
        boxShadow: [
          BoxShadow(
            color: _primary.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFDED9EB),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  secimVar
                      ? Icons.location_on_rounded
                      : Icons.touch_app_rounded,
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
                      secimVar ? 'Seçilen Konum' : 'Bir Konum Seçin',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      secimVar
                          ? 'Adres ve koordinat bilgileri'
                          : 'Haritaya dokunarak bir nokta belirleyin.',
                      style: const TextStyle(fontSize: 11, color: _muted),
                    ),
                  ],
                ),
              ),
              if (secimVar)
                IconButton(
                  tooltip: 'Seçimi temizle',
                  onPressed: _secimiTemizle,
                  icon: const Icon(Icons.close_rounded, color: _muted),
                ),
            ],
          ),
          if (secimVar) ...[
            const SizedBox(height: 12),
            if (_isLoadingAddress)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _primary,
                      ),
                    ),
                    SizedBox(width: 11),
                    Text(
                      'Adres bilgisi alınıyor...',
                      style: TextStyle(fontSize: 12, color: _muted),
                    ),
                  ],
                ),
              )
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F5FC),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.home_outlined, color: _primary, size: 19),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        _adresMetni(),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: _text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Enlem: ${_selectedLocation!.latitude.toStringAsFixed(6)}  •  Boylam: ${_selectedLocation!.longitude.toStringAsFixed(6)}',
                style: const TextStyle(fontSize: 10, color: _muted),
              ),
            ],
          ],
          // Kayıtlı konum seçiliyse yeni kayıt butonu gösterilmez.
          if (!_seciliKonumKayitli) ...[
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: !secimVar || _isLoadingAddress
                    ? null
                    : _konumuKaydet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primary,
                  disabledBackgroundColor: const Color(0xFFE7E3EF),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: const Color(0xFF9D98AA),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.bookmark_add_rounded, size: 20),
                    const SizedBox(width: 9),
                    Text(
                      secimVar
                          ? 'Bu Konumu Kullan'
                          : 'Önce Haritadan Konum Seçin',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // HARİTA İŞARETLERİNİ OLUŞTUR
  List<Marker> _haritaIsaretleriniOlustur() {
    final markers = <Marker>[];
    final gruplar = _konumGruplariniOlustur();
    for (final grup in gruplar) {
      final merkez = _kumeMerkeziniBul(grup);
      if (grup.length > 1) {
        // Birden fazla yakın konum varsa küme göster.
        markers.add(
          Marker(
            point: merkez,
            width: 64,
            height: 64,
            child: _kumeIsareti(grup),
          ),
        );
      } else {
        // Tek konum varsa normal fotoğraflı işaret göster.
        markers.add(
          Marker(
            point: merkez,
            width: 120,
            height: 90,
            child: GestureDetector(
              onTap: () {
                setState(() {
                  // Önceden seçilmiş yeni konumu temizle.
                  _selectedLocation = null;
                  _addressDetails = null;
                  _isLoadingAddress = false;
                  _seciliKonumKayitli = false;
                  // Kayıtlı konum önizlemesini aç.
                  _onizlemeKonumu = grup.first;
                });
              },
              child: _konumIsareti(grup.first),
            ),
          ),
        );
      }
    }
    // Yalnızca yeni seçilen noktalarda mor imleç göster.
    if (_selectedLocation != null && !_seciliKonumKayitli) {
      markers.add(
        Marker(
          point: _selectedLocation!,
          width: 60,
          height: 60,
          child: const Icon(Icons.location_pin, color: _primary, size: 52),
        ),
      );
    }
    return markers;
  }

  // ANA EKRAN
  @override
  Widget build(BuildContext context) {
    final klavyeAcik = MediaQuery.of(context).viewInsets.bottom > 0;
    return Scaffold(
      backgroundColor: _page,
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              mapController: _mapController.mapController,
              options: MapOptions(
                initialCenter: _turkeyCenter,
                initialZoom: 5.5,
                onMapReady: () {
                  _haritaHazir = true;
                  if (widget.selectedLocation != null) {
                    final konum = widget.selectedLocation!;
                    _seciliKonumKayitli = true;
                    _otomatikOdaklamaYapildi = true;
                    _mapController.mapController.move(konum, 16);
                    _adresiBul(konum, kayitliKonum: true);
                  } else {
                    _kayitliKonumlaraOdaklan();
                  }
                },
                onPositionChanged: (camera, hasGesture) {
                  if ((_currentZoom - camera.zoom).abs() > 0.01) {
                    setState(() {
                      _currentZoom = camera.zoom;
                    });
                  }
                },
                onTap: (tapPosition, point) {
                  setState(() {
                    _onizlemeKonumu = null;
                  });
                  _adresiBul(point, kayitliKonum: false);
                },
                onLongPress: (tapPosition, point) {
                  setState(() {
                    _onizlemeKonumu = null;
                  });
                  _adresiBul(point, kayitliKonum: false);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.konum_uygulamasi',
                ),
                if (_kayitliKonumlar.isNotEmpty ||
                    (_selectedLocation != null && !_seciliKonumKayitli))
                  MarkerLayer(markers: _haritaIsaretleriniOlustur()),
              ],
            ),
          ),
          // Kayıtlı konum görüntülenmiyorsa üst başlık ve arama göster.
          if (!_seciliKonumKayitli)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!klavyeAcik) ...[
                            _ustBaslik(),
                            const SizedBox(height: 11),
                          ],
                          _aramaKutusu(),
                          _adresAramaSonuclariWidget(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Kayıtlı konum görüntülenmiyorsa GPS butonunu göster.
          if (!_seciliKonumKayitli)
            Positioned(
              right: 18,
              bottom: _selectedLocation == null ? 24 : 235,
              child: SafeArea(child: _mevcutKonumButonu()),
            ),
          // KAYITLI KONUM ÖNİZLEME KARTI
          if (_onizlemeKonumu != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 105,
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: _konumOnizlemeKarti(),
                  ),
                ),
              ),
            ),
          // ALT PANEL - YALNIZCA YENİ KONUM SEÇİLDİĞİNDE
          if (_selectedLocation != null && !_seciliKonumKayitli && !klavyeAcik)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 900),
                    child: _konumPaneli(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
