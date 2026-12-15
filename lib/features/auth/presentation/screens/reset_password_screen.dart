import '../../../../core/errors/app_exception.dart';

import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../../../../core/di/auth_dependencies.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();

  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late final AuthController _authController;

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSuccess = false;

  static const Color _primaryColor = Color(0xFF8064D8);
  static const Color _darkPurple = Color(0xFF57439D);
  static const Color _textColor = Color(0xFF29243D);
  static const Color _secondaryTextColor = Color(0xFF89849B);

  @override
  void initState() {
    super.initState();
    _authController = AuthDependencies.createAuthController();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (_isLoading || _isSuccess) return;

    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      await _authController.updatePassword(password: _passwordController.text);

      if (!mounted) return;

      setState(() {
        _isSuccess = true;
      });
    } on AppException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _darkPurple,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _finish() async {
    await _authController.signOut();

    if (!mounted) return;

    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  InputDecoration _inputDecoration({
    required String label,
    required Widget suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _secondaryTextColor),
      prefixIcon: const Icon(Icons.lock_outline_rounded, color: _primaryColor),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFFAF9FD),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFECE8F5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFECE8F5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _primaryColor, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F5FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F5FC),
        elevation: 0,
        title: const Text(
          'Yeni Şifre Belirle',
          style: TextStyle(color: _textColor, fontWeight: FontWeight.w700),
        ),
        iconTheme: const IconThemeData(color: _textColor),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Container(
                padding: const EdgeInsets.all(24),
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
                child: _isSuccess ? _buildSuccess() : _buildForm(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.lock_reset_rounded, color: _primaryColor, size: 55),
          const SizedBox(height: 20),
          const Text(
            'Yeni şifreni oluştur',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: _textColor,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Hesabın için yeni bir şifre belirle.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: _secondaryTextColor),
          ),
          const SizedBox(height: 28),

          // Yeni şifre
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: _inputDecoration(
              label: 'Yeni şifre',
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: _secondaryTextColor,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Yeni şifreni gir.';
              }

              if (value.length < 6) {
                return 'Şifre en az 6 karakter olmalı.';
              }

              return null;
            },
          ),

          const SizedBox(height: 17),

          // Yeni şifre tekrarı
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            decoration: _inputDecoration(
              label: 'Yeni şifreyi tekrar gir',
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscureConfirmPassword = !_obscureConfirmPassword;
                  });
                },
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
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

          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _updatePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Şifremi Güncelle',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccess() {
    return Column(
      children: [
        const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF39A779),
          size: 65,
        ),
        const SizedBox(height: 20),
        const Text(
          'Şifren başarıyla değiştirildi!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: _textColor,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Artık yeni şifrenle hesabına giriş yapabilirsin.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: _secondaryTextColor),
        ),
        const SizedBox(height: 27),
        SizedBox(
          width: double.infinity,
          height: 53,
          child: ElevatedButton(
            onPressed: _finish,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Giriş Ekranına Dön',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
