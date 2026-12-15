import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;

  List<CameraDescription> _kameralar = [];
  int _kameraIndex = 0;

  bool _kameraHazir = false;
  bool _fotoCekiliyor = false;
  bool _kameraBaslatiliyor = false;
  bool _kameraDegistiriliyor = false;
  bool _ekrandanCikiliyor = false;

  String? _hata;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _kamerayiBaslat();
  }

  // Kamerayı başlatır. İlk açılışta arka kamerayı seçer.
  Future<void> _kamerayiBaslat() async {
    if (_kameraBaslatiliyor || _ekrandanCikiliyor) return;

    _kameraBaslatiliyor = true;

    try {
      if (_kameralar.isEmpty) {
        _kameralar = await availableCameras();

        if (!mounted || _ekrandanCikiliyor) return;

        if (_kameralar.isEmpty) {
          throw Exception('Kullanılabilir kamera bulunamadı.');
        }

        final arkaKameraIndex = _kameralar.indexWhere(
          (kamera) => kamera.lensDirection == CameraLensDirection.back,
        );

        _kameraIndex = arkaKameraIndex >= 0 ? arkaKameraIndex : 0;
      }

      await _kamerayiKur(_kameralar[_kameraIndex]);
    } catch (e) {
      if (!mounted || _ekrandanCikiliyor) return;

      setState(() {
        _kameraHazir = false;
        _hata = 'Kamera açılamadı. Kamera iznini kontrol et.\n$e';
      });
    } finally {
      _kameraBaslatiliyor = false;
    }
  }

  // Seçilen kamerayı hazırlar.
  Future<void> _kamerayiKur(CameraDescription kamera) async {
    final yeniController = CameraController(
      kamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await yeniController.initialize();

    if (!mounted || _ekrandanCikiliyor) {
      await yeniController.dispose();
      return;
    }

    _controller = yeniController;

    setState(() {
      _kameraHazir = true;
      _hata = null;
    });
  }

  // Ön ve arka kamera arasında geçiş yapar.
  Future<void> _kamerayiDegistir() async {
    if (_kameralar.length < 2 ||
        _kameraDegistiriliyor ||
        _fotoCekiliyor ||
        _kameraBaslatiliyor ||
        _ekrandanCikiliyor) {
      return;
    }

    setState(() {
      _kameraDegistiriliyor = true;
      _kameraHazir = false;
      _hata = null;
    });

    try {
      await _kamerayiDurdur();

      final mevcutKamera = _kameralar[_kameraIndex];

      final digerKameraIndex = _kameralar.indexWhere(
        (kamera) => kamera.lensDirection != mevcutKamera.lensDirection,
      );

      if (digerKameraIndex < 0) {
        throw Exception('Diğer kamera bulunamadı.');
      }

      _kameraIndex = digerKameraIndex;

      await _kamerayiKur(_kameralar[_kameraIndex]);
    } catch (e) {
      if (!mounted || _ekrandanCikiliyor) return;

      setState(() {
        _kameraHazir = false;
        _hata = 'Kamera değiştirilemedi.\n$e';
      });
    } finally {
      _kameraDegistiriliyor = false;
    }
  }

  // Kamerayı durdurur ve kaynakları serbest bırakır.
  Future<void> _kamerayiDurdur() async {
    final controller = _controller;

    _controller = null;
    _kameraHazir = false;

    if (controller != null) {
      try {
        await controller.dispose();
      } catch (e) {
        debugPrint('Kamera kapatma hatası: $e');
      }
    }
  }

  // Fotoğraf çeker ve önceki ekrana döner.
  Future<void> _fotoCek() async {
    final controller = _controller;

    if (controller == null ||
        !controller.value.isInitialized ||
        _fotoCekiliyor ||
        _ekrandanCikiliyor ||
        _kameraDegistiriliyor) {
      return;
    }

    setState(() {
      _fotoCekiliyor = true;
    });

    try {
      final foto = await controller.takePicture();

      if (!mounted) return;

      _ekrandanCikiliyor = true;

      await _kamerayiDurdur();

      if (!mounted) return;

      Navigator.of(context).pop(foto);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _fotoCekiliyor = false;
        _hata = 'Fotoğraf çekilemedi: $e';
      });
    }
  }

  // Kamera ekranından güvenli şekilde çıkar.
  Future<void> _kameradanCik() async {
    if (_ekrandanCikiliyor) return;

    _ekrandanCikiliyor = true;

    await _kamerayiDurdur();

    if (!mounted) return;

    Navigator.of(context).pop();
  }

  // Uygulamanın yaşam döngüsünü takip eder.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _kamerayiDurdur();
    } else if (state == AppLifecycleState.resumed) {
      if (!_ekrandanCikiliyor) {
        _kamerayiBaslat();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _ekrandanCikiliyor = true;

    final controller = _controller;
    _controller = null;

    controller?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _kameradanCik();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _kameradanCik,
          ),
          title: const Text('Fotoğraf Çek'),
          actions: [
            IconButton(
              tooltip: 'Ön / Arka Kamerayı Değiştir',
              icon: const Icon(Icons.cameraswitch),
              onPressed: _kamerayiDegistir,
            ),
          ],
        ),
        body: SafeArea(
          child: _hata != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.camera_alt_outlined,
                          color: Colors.white,
                          size: 55,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _hata!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () async {
                            setState(() {
                              _hata = null;
                              _kameraHazir = false;
                            });

                            await _kamerayiBaslat();
                          },
                          child: const Text('Tekrar Dene'),
                        ),
                      ],
                    ),
                  ),
                )
              : !_kameraHazir || _controller == null
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final previewSize = _controller!.value.previewSize;

                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,

                            // Çift dokunmayla kamera değiştir.
                            onDoubleTap: _kamerayiDegistir,

                            // Yatay kaydırmayla kamera değiştir.
                            onHorizontalDragEnd: (details) {
                              final hiz = details.primaryVelocity ?? 0;

                              if (hiz.abs() > 250) {
                                _kamerayiDegistir();
                              }
                            },

                            child: Center(
                              child: previewSize == null
                                  ? CameraPreview(_controller!)
                                  : AspectRatio(
                                      // Görüntüyü esnetmeden doğal oranında göster.
                                      aspectRatio:
                                          previewSize.height /
                                          previewSize.width,
                                      child: CameraPreview(_controller!),
                                    ),
                            ),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: GestureDetector(
                        onTap: _fotoCek,
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 5),
                            color: Colors.white24,
                          ),
                          child: _fotoCekiliyor
                              ? const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 34,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
