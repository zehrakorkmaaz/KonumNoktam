import '../../../../core/errors/app_exception.dart';

import 'package:flutter/material.dart';

import '../../../../core/di/auth_dependencies.dart';

import '../../../../core/di/locations_dependencies.dart';

class EditLocationScreen extends StatefulWidget {
  final Map<String, dynamic> konum;

  const EditLocationScreen({super.key, required this.konum});

  @override
  State<EditLocationScreen> createState() => _EditLocationScreenState();
}

class _EditLocationScreenState extends State<EditLocationScreen> {
  final _locationsController =
    LocationsDependencies.createLocationOperationsController();
  static const Color _primary = Color(0xFF5140E8);
  static const Color _page = Color(0xFFF5F2FF);
  static const Color _text = Color(0xFF171632);
  static const Color _muted = Color(0xFF65617F);

  late TextEditingController _adController;
  late TextEditingController _adresController;

  bool _kaydediliyor = false;

  @override
  void initState() {
    super.initState();

    _adController = TextEditingController(
      text: widget.konum['konum_adi']?.toString() ?? '',
    );

    _adresController = TextEditingController(
      text: widget.konum['adres']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _adController.dispose();
    _adresController.dispose();
    super.dispose();
  }

  void _mesajGoster(String mesaj, {bool hata = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),
        behavior: SnackBarBehavior.floating,
        backgroundColor: hata ? Colors.red.shade700 : _text,
      ),
    );
  }

  Future<void> _kaydet() async {
    if (_kaydediliyor) return;

    final yeniAd = _adController.text.trim();
    final yeniAdres = _adresController.text.trim();

    if (yeniAd.isEmpty) {
      _mesajGoster('Konum adı boş olamaz.', hata: true);
      return;
    }

    final userId = AuthDependencies.createGetCurrentUserUseCase()()?.id;
    final konumId = widget.konum['id'];

    if (userId == null || konumId == null) {
      _mesajGoster('Kullanıcı veya konum bilgisi bulunamadı.', hata: true);
      return;
    }

    setState(() {
      _kaydediliyor = true;
    });

    try {
      await _locationsController.updateLocation(
        locationId: konumId,
        values: {'konum_adi': yeniAd, 'adres': yeniAdres},
      );

      if (!mounted) return;

      Navigator.of(context).pop({'konum_adi': yeniAd, 'adres': yeniAdres});
    } on AppException catch (e) {
      _mesajGoster('Kaydetme hatası: ${e.message}', hata: true);
    } catch (_) {
      _mesajGoster('Konum bilgileri kaydedilemedi.', hata: true);
    } finally {
      if (mounted) {
        setState(() {
          _kaydediliyor = false;
        });
      }
    }
  }

  Widget _alan({
    required String baslik,
    required String ipucu,
    required TextEditingController controller,
    required IconData ikon,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          baslik,
          style: const TextStyle(
            color: _text,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 9),
        TextField(
          controller: controller,
          maxLines: maxLines,
          maxLength: maxLength,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: ipucu,
            counterText: '',
            prefixIcon: Padding(
              padding: EdgeInsets.only(top: maxLines > 1 ? 12 : 0),
              child: Icon(ikon, color: _primary),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(color: Color(0xFFE9E3FC)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(color: Color(0xFFE9E3FC)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(color: _primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _page,
      appBar: AppBar(
        backgroundColor: _page,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text(
          'Konumu Düzenle',
          style: TextStyle(
            color: _text,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE9E3FC)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Konum bilgilerini güncelle',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: _text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Konumuna kolayca ulaşabilmek için adını '
                    've adresini düzenleyebilirsin.',
                    style: TextStyle(fontSize: 13, height: 1.5, color: _muted),
                  ),
                  const SizedBox(height: 26),
                  _alan(
                    baslik: 'Konum adı',
                    ipucu: 'Örn. Evim, İş yerim',
                    controller: _adController,
                    ikon: Icons.location_on_outlined,
                    maxLength: 60,
                  ),
                  const SizedBox(height: 24),
                  _alan(
                    baslik: 'Adres',
                    ipucu: 'Konum adresini gir',
                    controller: _adresController,
                    ikon: Icons.home_outlined,
                    maxLines: 4,
                    maxLength: 500,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: _primary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Bu işlem konum adını ve adresini günceller. '
                      'Harita koordinatların ve fotoğrafların korunur.',
                      style: TextStyle(color: _text, fontSize: 12, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: SizedBox(
            height: 54,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _kaydediliyor ? null : _kaydet,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: _primary.withValues(alpha: 0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _kaydediliyor
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Değişiklikleri Kaydet',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
