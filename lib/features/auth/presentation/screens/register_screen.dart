import '../../../../core/errors/app_exception.dart';

import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../../../../core/di/auth_dependencies.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  late final AuthController _authController;

  bool _isLoading = false;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  static const Color _primaryColor = Color(0xFF8064D8);
  static const Color _darkPurple = Color(0xFF57439D);
  static const Color _pageColor = Color(0xFFF7F5FC);
  static const Color _textColor = Color(0xFF29243D);
  static const Color _secondaryTextColor = Color(0xFF89849B);

  @override
  void initState() {
    super.initState();
    _authController = AuthDependencies.createAuthController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();

    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _secondaryTextColor, fontSize: 14),
      prefixIcon: Icon(icon, size: 21, color: _primaryColor),
      suffixIcon: suffixIcon,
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

  Future<void> _register() async {
    if (_isLoading) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() => _isLoading = true);

    try {
      final response = await _authController.signUp(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (response.hasUser) {
        _showMessage(
          response.hasSession ? 'Kayıt başarılı! Artık giriş yapabilirsin.' : 'Kayıt oluşturuldu. E-posta doğrulaması gerekiyorsa gelen kutunu kontrol et.',
        );
      } else {
        _showMessage('Kayıt tamamlanamadı. Lütfen tekrar dene.');
      }
    } on AppException catch (error) {
      if (!mounted) return;
      _showMessage('Kayıt hatası: ${error.message}');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Beklenmeyen bir hata oluştu. Tekrar dene.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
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

  Widget _buildLogo() {
    return Container(
      width: 94,
      height: 94,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF9B82EA), Color(0xFF7053C5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(29),
        boxShadow: [
          BoxShadow(
            color: _primaryColor.withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Icon(
        Icons.person_add_alt_1_rounded,
        color: Colors.white,
        size: 43,
      ),
    );
  }

  Widget _buildRegisterCard() {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF55418B).withValues(alpha: 0.055),
            blurRadius: 22,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Yeni hesap oluştur',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _textColor,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Bilgilerini girerek hemen aramıza katıl.',
              style: TextStyle(
                fontSize: 13,
                color: _secondaryTextColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),

            // E-posta
            TextFormField(
              controller: _emailController,
              focusNode: _emailFocusNode,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              enableSuggestions: false,
              textCapitalization: TextCapitalization.none,
              onFieldSubmitted: (_) {
                _passwordFocusNode.requestFocus();
              },
              decoration: _inputDecoration(
                label: 'E-posta adresi',
                icon: Icons.email_outlined,
              ),
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'E-posta adresini gir.';
                }

                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Geçerli bir e-posta adresi gir.';
                }

                return null;
              },
            ),

            const SizedBox(height: 17),

            // Şifre
            TextFormField(
              controller: _passwordController,
              focusNode: _passwordFocusNode,
              obscureText: !_isPasswordVisible,
              textInputAction: TextInputAction.next,
              onFieldSubmitted: (_) {
                _confirmPasswordFocusNode.requestFocus();
              },
              decoration: _inputDecoration(
                label: 'Şifre',
                icon: Icons.lock_outline_rounded,
                suffixIcon: IconButton(
                  tooltip: _isPasswordVisible
                      ? 'Şifreyi gizle'
                      : 'Şifreyi göster',
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: _secondaryTextColor,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Şifre oluştur.';
                }

                if (value.length < 6) {
                  return 'Şifre en az 6 karakter olmalı.';
                }

                return null;
              },
            ),

            const SizedBox(height: 17),

            // Şifre tekrarı
            TextFormField(
              controller: _confirmPasswordController,
              focusNode: _confirmPasswordFocusNode,
              obscureText: !_isConfirmPasswordVisible,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _register(),
              decoration: _inputDecoration(
                label: 'Şifre tekrarı',
                icon: Icons.lock_reset_rounded,
                suffixIcon: IconButton(
                  tooltip: _isConfirmPasswordVisible
                      ? 'Şifreyi gizle'
                      : 'Şifreyi göster',
                  onPressed: () {
                    setState(() {
                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                    });
                  },
                  icon: Icon(
                    _isConfirmPasswordVisible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: _secondaryTextColor,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Şifreni tekrar gir.';
                }

                if (value != _passwordController.text) {
                  return 'Şifreler birbiriyle eşleşmiyor.';
                }

                return null;
              },
            ),

            const SizedBox(height: 25),

            // Kayıt butonu
            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColor,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _primaryColor.withValues(
                    alpha: 0.55,
                  ),
                  elevation: 3,
                  shadowColor: _primaryColor.withValues(alpha: 0.25),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Hesap Oluştur',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 9),
                          Icon(Icons.arrow_forward_rounded, size: 19),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageColor,
      appBar: AppBar(
        title: const Text(
          'Hesap Oluştur',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: _textColor,
          ),
        ),
        backgroundColor: _pageColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: _textColor),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 25, 22, 30),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: _buildLogo()),
                  const SizedBox(height: 27),
                  const Text(
                    'Aramıza katıl!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Hesabını oluştur, önemli konumlarını kolayca kaydet.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: _secondaryTextColor,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildRegisterCard(),
                  const SizedBox(height: 24),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 15,
                        color: _secondaryTextColor,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Şifren en az 6 karakter olmalıdır.',
                        style: TextStyle(
                          fontSize: 11,
                          color: _secondaryTextColor,
                        ),
                      ),
                    ],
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
