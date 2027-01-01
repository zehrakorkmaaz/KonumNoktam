import 'package:flutter/material.dart';

import '../../../../core/di/auth_dependencies.dart';

import '../../../../core/di/profile_dependencies.dart';
import '../../../../core/di/locations_dependencies.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigate;

  const HomeScreen({super.key, this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _primary = Color(0xFF5140E8);
  static const Color _purple = Color(0xFF8063F5);
  static const Color _page = Color(0xFFF7F5FC);
  static const Color _text = Color(0xFF171632);
  static const Color _muted = Color(0xFF77738D);


  late final _profileController =
    ProfileDependencies.createProfileController();
  String _displayName = '';
  String _avatarIcon = 'person';

  int _locationCount = 0;
  int _favoriteCount = 0;
  List<Map<String, dynamic>> _recentLocations = [];

  bool _profileLoading = true;
  bool _locationsLoading = true;

  @override
  void initState() {
    super.initState();
    _profilBilgileriniYukle();
    _konumBilgileriniYukle();
  }

  Future<void> _profilBilgileriniYukle() async {
    final user = AuthDependencies.createGetCurrentUserUseCase()();

    if (user == null) {
      if (mounted) setState(() => _profileLoading = false);
      return;
    }

    try {
      final result = await _profileController.getProfile();

      if (!mounted) return;
      setState(() {
        _displayName = result?['full_name']?.toString().trim() ?? '';
        _avatarIcon =
            result?['avatar_icon']?.toString().trim().toLowerCase() ?? 'person';
        if (_avatarIcon.isEmpty) _avatarIcon = 'person';
        _profileLoading = false;
      });
    } catch (e) {
      debugPrint('Profil yükleme hatası: $e');
      if (mounted) setState(() => _profileLoading = false);
    }
  }

  Future<void> _konumBilgileriniYukle() async {
    final user = AuthDependencies.createGetCurrentUserUseCase()();

    if (user == null) {
      if (mounted) setState(() => _locationsLoading = false);
      return;
    }

    try {
      final result =
          await LocationsDependencies.createSavedLocationsController()
              .getSavedLocations();

      if (!mounted) return;

      final locations = List<Map<String, dynamic>>.from(result);
      final favorites = locations.where((location) {
        final value = location['is_favorite'];
        return value == true || value?.toString().toLowerCase() == 'true';
      }).length;

      setState(() {
        _locationCount = locations.length;
        _favoriteCount = favorites;
        _recentLocations = locations.take(3).toList();
        _locationsLoading = false;
      });
    } catch (e) {
      debugPrint('Konum bilgileri yüklenemedi: $e');
      if (mounted) setState(() => _locationsLoading = false);
    }
  }

  String _tarihFormatla(dynamic value) {
    if (value == null) return '';
    final date = DateTime.tryParse(value.toString());
    if (date == null) return '';
    final localDate = date.toLocal();
    return '${localDate.day.toString().padLeft(2, '0')}.'
        '${localDate.month.toString().padLeft(2, '0')}.'
        '${localDate.year}';
  }

  IconData _profilIkonu(String icon) {
    switch (icon.trim().toLowerCase()) {
      case 'woman':
        return Icons.woman_rounded;
      case 'man':
        return Icons.man_rounded;
      case 'face':
        return Icons.face_rounded;
      case 'cat':
        return Icons.pets_rounded;
      case 'dog':
        return Icons.cruelty_free_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'rocket':
        return Icons.rocket_launch_rounded;
      case 'nature':
        return Icons.eco_rounded;
      case 'sports':
        return Icons.sports_soccer_rounded;
      case 'music':
        return Icons.music_note_rounded;
      case 'travel':
        return Icons.flight_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  void _sayfayaGit(int index) => widget.onNavigate?.call(index);

  Future<void> _cikisYap() async {
    await AuthDependencies.createAuthController().signOut();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  BoxDecoration _kartDekorasyonu({double radius = 20}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: const Color(0xFFECE8F6)),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF6550B8).withValues(alpha: 0.045),
          blurRadius: 16,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  Widget _ustBaslik() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF8069FF), Color(0xFF4433DB)],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: ClipRRect(
  borderRadius: BorderRadius.circular(12),
  child: Image.asset(
    'assets/images/logo.png',
    width: 48,
    height: 48,
    fit: BoxFit.cover,
  ),
),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Text(
            'Konum Noktam',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: _text,
              letterSpacing: -0.5,
            ),
          ),
        ),
        IconButton(
          onPressed: _cikisYap,
          tooltip: 'Çıkış yap',
          icon: const Icon(Icons.logout_rounded, color: _muted),
        ),
        const SizedBox(width: 3),
        InkWell(
          onTap: () => _sayfayaGit(3),
          borderRadius: BorderRadius.circular(30),
          child: Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFC8B8FF), Color(0xFF8064EE)],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: _profileLoading
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      _profilIkonu(_avatarIcon),
                      color: Colors.white,
                      size: 25,
                    ),
            ),
          ),
        ),
      ],
    );
  }

  String _kullaniciAdi() {
    if (_displayName.isNotEmpty) return _displayName;
    final email = AuthDependencies.createGetCurrentUserUseCase()()?.email ?? '';
    return email.contains('@') ? email.split('@').first : 'Kullanıcı';
  }

  Widget _karsilamaAlani() {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Merhaba, ${_kullaniciAdi()} 👋',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w900,
              color: _text,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Kaydettiğin yerlere kolayca ulaş.',
            style: TextStyle(fontSize: 13, color: _muted),
          ),
        ],
      ),
    );
  }

  Widget _ozetAlani() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            constraints: const BoxConstraints(minHeight: 126),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF7961F3), Color(0xFF4935D7)],
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: _primary.withValues(alpha: 0.17),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'KAYITLI KONUM',
                  style: TextStyle(
                    color: Color(0xFFE8E2FF),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _locationsLoading ? '...' : '$_locationCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Tüm kayıtlı yerlerin',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          flex: 2,
          child: Container(
            constraints: const BoxConstraints(minHeight: 126),
            padding: const EdgeInsets.all(15),
            decoration: _kartDekorasyonu(radius: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0EBFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: _purple,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  _locationsLoading ? '...' : '$_favoriteCount',
                  style: const TextStyle(
                    color: _text,
                    fontSize: 25,
                    height: 1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Favori',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _hizliErisim() {
    return Row(
      children: [
        Expanded(
          child: _hizliErisimButonu(
            icon: Icons.add_location_alt_rounded,
            title: 'Yeni konum ekle',
            subtitle: 'Haritadan seç',
            onTap: () => _sayfayaGit(1),
            filled: true,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: _hizliErisimButonu(
            icon: Icons.bookmark_outline_rounded,
            title: 'Kayıtlı konumlar',
            subtitle: 'Konumlarını yönet',
            onTap: () => _sayfayaGit(2),
          ),
        ),
      ],
    );
  }

  Widget _hizliErisimButonu({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    return Material(
      color: filled ? const Color(0xFF5140E8) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          constraints: const BoxConstraints(minHeight: 106),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: filled ? null : Border.all(color: const Color(0xFFECE8F6)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: filled ? Colors.white : _primary, size: 23),
              const SizedBox(height: 9),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: filled ? Colors.white : _text,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: filled ? Colors.white70 : _muted,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sonKaydedilenler() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
      decoration: _kartDekorasyonu(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Son kaydedilenler',
                  style: TextStyle(
                    color: _text,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => _sayfayaGit(2),
                style: TextButton.styleFrom(
                  foregroundColor: _primary,
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  minimumSize: const Size(0, 32),
                ),
                child: const Text(
                  'Tümünü gör',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          if (_locationsLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: SizedBox(
                  width: 21,
                  height: 21,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: _primary,
                  ),
                ),
              ),
            )
          else if (_recentLocations.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 8, 2, 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_off_outlined,
                    color: _muted,
                    size: 22,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Henüz kayıtlı bir konumun yok.',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ),
                ],
              ),
            )
          else
            ..._recentLocations.asMap().entries.map((entry) {
              final index = entry.key;
              final location = entry.value;
              final name = location['konum_adi']?.toString().trim();
              final title = name == null || name.isEmpty
                  ? 'İsimsiz konum'
                  : name;
              final date = _tarihFormatla(location['created_at']);
              final favorite =
                  location['is_favorite'] == true ||
                  location['is_favorite']?.toString().toLowerCase() == 'true';

              return Column(
                children: [
                  if (index > 0)
                    const Divider(height: 1, color: Color(0xFFF0EDF7)),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEDE9FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: _primary,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: _text,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (date.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  date,
                                  style: const TextStyle(
                                    color: _muted,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (favorite)
                          const Padding(
                            padding: EdgeInsets.only(right: 5),
                            child: Icon(
                              Icons.favorite_rounded,
                              color: _purple,
                              size: 15,
                            ),
                          ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFFAAA5BC),
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _page,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: _page,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 66,
        titleSpacing: 0,
        title: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: _ustBaslik(),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 850;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: RefreshIndicator(
                  onRefresh: () async {
                    await Future.wait([
                      _profilBilgileriniYukle(),
                      _konumBilgileriniYukle(),
                    ]);
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      wide ? 24 : 17,
                      10,
                      wide ? 24 : 17,
                      28,
                    ),
                    children: [
                      _karsilamaAlani(),
                      _ozetAlani(),
                      const SizedBox(height: 20),
                      _hizliErisim(),
                      const SizedBox(height: 22),
                      _sonKaydedilenler(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
