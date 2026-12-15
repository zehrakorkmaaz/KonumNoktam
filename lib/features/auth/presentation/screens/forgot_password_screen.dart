import '../../../../core/errors/app_exception.dart';

import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../../../../core/di/auth_dependencies.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  late final AuthController _authController;

  bool _isSending = false;
  String? _message;
  bool _isSuccess = false;

  static const Color _primaryColor = Color(0xFF8064D8);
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
    super.dispose();
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      labelText: 'E-posta adresi',
      labelStyle: const TextStyle(color: _secondaryTextColor, fontSize: 14),
      prefixIcon: const Icon(Icons.email_outlined, color: _primaryColor),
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

  Future<void> _sendResetEmail() async {
    if (_isSending) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSending = true;
      _message = null;
      _isSuccess = false;
    });

    try {
      await _authController.sendPasswordResetEmail(
        email: _emailController.text.trim(),
        redirectTo: 'http://localhost:8080',
      );

      if (!mounted) return;

      setState(() {
        _isSuccess = true;
        _message =
            'Şifre sıfırlama bağlantısı e-posta adresine gönderildi. '
            'Gelen kutunu ve spam klasörünü kontrol et.';
      });
    } on AppException catch (e) {
      if (!mounted) return;

      setState(() {
        _isSuccess = false;
        _message = 'E-posta gönderilemedi: ${e.message}';
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isSuccess = false;
        _message = 'Bir hata oluştu. Lütfen tekrar dene.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  Widget _buildMessage() {
    if (_message == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: _isSuccess ? const Color(0xFFE9F7EF) : const Color(0xFFFCEBEC),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _isSuccess
                ? Icons.check_circle_outline_rounded
                : Icons.error_outline_rounded,
            color: _isSuccess
                ? const Color(0xFF26834A)
                : const Color(0xFFD34D59),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              _message!,
              style: TextStyle(
                color: _isSuccess
                    ? const Color(0xFF246C40)
                    : const Color(0xFF873B43),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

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
          'Şifremi Unuttum',
          style: TextStyle(
            color: _textColor,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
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
                      Container(
                        width: 66,
                        height: 66,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0EBFF),
                          borderRadius: BorderRadius.circular(21),
                        ),
                        child: const Icon(
                          Icons.lock_reset_rounded,
                          color: _primaryColor,
                          size: 34,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Şifreni yenile',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _textColor,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Şifre sıfırlama işlemi için hesabına kayıtlı e-posta adresini gir.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _secondaryTextColor,
                          fontSize: 13,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 25),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.none,
                        enabled: !_isSending,
                        decoration: _inputDecoration(),
                        validator: (value) {
                          final email = value?.trim() ?? '';

                          if (email.isEmpty) {
                            return 'E-posta adresini gir.';
                          }

                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(email)) {
                            return 'Geçerli bir e-posta adresi gir.';
                          }

                          return null;
                        },
                        onFieldSubmitted: (_) => _sendResetEmail(),
                      ),
                      if (_message != null) ...[
                        const SizedBox(height: 18),
                        _buildMessage(),
                      ],
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 53,
                        child: ElevatedButton(
                          onPressed: _isSending ? null : _sendResetEmail,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: _primaryColor.withValues(
                              alpha: 0.55,
                            ),
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isSending
                              ? const SizedBox(
                                  width: 21,
                                  height: 21,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  _isSuccess
                                      ? 'Tekrar Gönder'
                                      : 'Sıfırlama Bağlantısı Gönder',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
