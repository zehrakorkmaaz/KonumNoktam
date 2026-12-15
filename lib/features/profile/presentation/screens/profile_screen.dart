import '../../../../core/errors/app_exception.dart';

import 'package:flutter/material.dart';

import '../../../../core/di/auth_dependencies.dart';

import '../../../../core/di/profile_dependencies.dart';
import '../widgets/change_password_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  static const Color _primaryColor = Color(0xFF8064D8);
  static const Color _darkPurple = Color(0xFF57439D);
  static const Color _pageColor = Color(0xFFF7F5FC);
  static const Color _cardColor = Colors.white;
  static const Color _textColor = Color(0xFF29243D);
  static const Color _secondaryTextColor = Color(0xFF89849B);


late final _profileController =
    ProfileDependencies.createProfileController();
  bool _isLoading = true;
  bool _isSaving = false;

  String _selectedIcon = 'person';

  String _savedName = '';
  String _savedPhone = '';
  String _savedIcon = 'person';

  final Map<String, IconData> _profileIcons = const {
    'person': Icons.person_rounded,
    'woman': Icons.woman_rounded,
    'man': Icons.man_rounded,
    'face': Icons.face_rounded,
    'cat': Icons.pets_rounded,
    'dog': Icons.cruelty_free_rounded,
    'star': Icons.star_rounded,
    'rocket': Icons.rocket_launch_rounded,
    'nature': Icons.eco_rounded,
    'sports': Icons.sports_soccer_rounded,
    'music': Icons.music_note_rounded,
    'travel': Icons.flight_rounded,
  };

  bool get _hasChanges {
    return _nameController.text.trim() != _savedName ||
        _phoneController.text.trim() != _savedPhone ||
        _selectedIcon != _savedIcon;
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final user = AuthDependencies.createGetCurrentUserUseCase()();

    if (user == null) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showMessage('Oturum açmanız gerekiyor.');
      }
      return;
    }

    try {
      final result = await _profileController.getProfile();

      if (!mounted) return;

      if (result != null) {
        _nameController.text = result['full_name']?.toString() ?? '';

        _phoneController.text = result['phone']?.toString() ?? '';

        final icon = result['avatar_icon']?.toString() ?? 'person';

        if (_profileIcons.containsKey(icon)) {
          _selectedIcon = icon;
        }
      }

      _savedName = _nameController.text.trim();
      _savedPhone = _phoneController.text.trim();
      _savedIcon = _selectedIcon;
    } catch (e) {
      if (mounted) {
        _showMessage('Profil bilgileri yüklenemedi: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_isSaving || !_hasChanges) return;

    if (!_formKey.currentState!.validate()) return;

    final user = AuthDependencies.createGetCurrentUserUseCase()();

    if (user == null) {
      _showMessage('Oturum açmanız gerekiyor.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isSaving = true);

    final newName = _nameController.text.trim();
    final newPhone = _phoneController.text.trim();
    final newIcon = _selectedIcon;

    try {
      await _profileController.saveProfile(
        name: newName,
        phone: newPhone,
        avatarIcon: newIcon,
      );

      if (!mounted) return;

      setState(() {
        _savedName = newName;
        _savedPhone = newPhone;
        _savedIcon = newIcon;
      });

      _showMessage('Profil bilgilerin kaydedildi.');
    } on AppException catch (e) {
      if (mounted) {
        _showMessage('Kayıt hatası: ${e.message}');
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Profil kaydedilemedi. Tekrar deneyin.');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: _darkPurple,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Future<void> _chooseIcon() async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440, maxHeight: 520),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profil ikonunu seç',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Seni yansıtan bir simge seçebilirsin.',
                    style: TextStyle(fontSize: 13, color: _secondaryTextColor),
                  ),
                  const SizedBox(height: 22),
                  Flexible(
                    child: GridView.builder(
                      shrinkWrap: true,
                      itemCount: _profileIcons.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1,
                          ),
                      itemBuilder: (context, index) {
                        final entry = _profileIcons.entries.elementAt(index);

                        final selected = entry.key == _selectedIcon;

                        return InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.pop(dialogContext, entry.key);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: selected
                                  ? _primaryColor.withValues(alpha: 0.12)
                                  : _pageColor,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: selected
                                    ? _primaryColor
                                    : const Color(0xFFECE8F5),
                                width: selected ? 1.7 : 1,
                              ),
                            ),
                            child: Icon(
                              entry.value,
                              size: 31,
                              color: selected
                                  ? _primaryColor
                                  : const Color(0xFF777187),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text(
                        'Vazgeç',
                        style: TextStyle(
                          color: _secondaryTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() => _selectedIcon = chosen);
    }
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _secondaryTextColor, fontSize: 14),
      prefixIcon: Icon(icon, size: 21, color: _primaryColor),
      filled: true,
      fillColor: const Color(0xFFFAF9FD),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Color(0xFFECE8F5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Color(0xFFECE8F5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: _primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: _textColor,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            color: _secondaryTextColor,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(String email) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAE3FF), Color(0xFFF5F0FF), Color(0xFFECE8FC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 5),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryColor.withValues(alpha: 0.13),
                      blurRadius: 18,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Icon(
                  _profileIcons[_selectedIcon] ?? Icons.person_rounded,
                  size: 55,
                  color: _primaryColor,
                ),
              ),
              Material(
                color: _primaryColor,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _chooseIcon,
                  child: const Padding(
                    padding: EdgeInsets.all(9),
                    child: Icon(
                      Icons.edit_rounded,
                      color: Colors.white,
                      size: 17,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _nameController.text.trim().isEmpty
                ? 'Profilini oluştur'
                : _nameController.text.trim(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _darkPurple,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF777087)),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: _chooseIcon,
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.face_retouching_natural_rounded,
                    size: 16,
                    color: _primaryColor,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Profil ikonunu değiştir',
                    style: TextStyle(
                      color: _darkPurple,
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
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF55418B).withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Kişisel bilgiler',
            'Profil bilgilerini istediğin zaman güncelleyebilirsin.',
          ),
          const SizedBox(height: 22),
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            decoration: _decoration('Ad Soyad', Icons.badge_outlined),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Ad soyad alanını doldur.';
              }
              return null;
            },
          ),
          const SizedBox(height: 17),
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onFieldSubmitted: (_) {
              if (_hasChanges) {
                _saveProfile();
              }
            },
            decoration: _decoration('Telefon numarası', Icons.phone_outlined),
            validator: (value) {
              final phone = value?.trim() ?? '';

              if (phone.isEmpty) {
                return 'Telefon numaranı gir.';
              }

              final digits = phone.replaceAll(RegExp(r'\D'), '');

              if (digits.length < 10 || digits.length > 15) {
                return 'Geçerli bir telefon numarası gir.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ChangePasswordDialog(),
    );
  }

  Widget _buildSaveButton() {
    final canSave = !_isSaving && _hasChanges;

    return SizedBox(
      height: 55,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: canSave ? _saveProfile : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          disabledBackgroundColor: const Color(0xFFE5E1EE),
          foregroundColor: Colors.white,
          disabledForegroundColor: const Color(0xFF9993A8),
          elevation: canSave ? 3 : 0,
          shadowColor: _primaryColor.withValues(alpha: 0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    canSave
                        ? Icons.check_circle_outline_rounded
                        : Icons.check_circle_rounded,
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Text(
                    canSave ? 'Değişiklikleri Kaydet' : 'Değişiklik bulunmuyor',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSecurityCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF55418B).withValues(alpha: 0.045),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Şifre ve Güvenlik',
            'Hesabının güvenliğini buradan yönetebilirsin.',
          ),
          const SizedBox(height: 17),
          InkWell(
            onTap: _showChangePasswordDialog,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F5FC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFECE8F5)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lock_reset_rounded,
                    color: _primaryColor,
                    size: 25,
                  ),
                  SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Şifre Değiştir',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: _textColor,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Hesabının şifresini güncelle.',
                          style: TextStyle(
                            fontSize: 12,
                            color: _secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: _secondaryTextColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = AuthDependencies.createGetCurrentUserUseCase()()?.email ?? '';

    return Scaffold(
      backgroundColor: _pageColor,
      appBar: AppBar(
        title: const Text(
          'Profilim',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: _textColor,
          ),
        ),
        centerTitle: true,
        backgroundColor: _pageColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: _textColor),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: _primaryColor))
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                      children: [
                        _buildProfileHeader(email),
                        const SizedBox(height: 27),
                        _buildInfoCard(),
                        const SizedBox(height: 22),
                        _buildSaveButton(),
                        const SizedBox(height: 22),
                        _buildSecurityCard(),
                        const SizedBox(height: 18),
                        const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                size: 14,
                                color: _secondaryTextColor,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Profil bilgilerin güvenli şekilde saklanır.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: _secondaryTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
