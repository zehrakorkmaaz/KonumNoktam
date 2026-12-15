import '../../../../core/errors/app_exception.dart';

import 'package:flutter/material.dart';

import '../../../../core/di/auth_dependencies.dart';

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  late final _authController = AuthDependencies.createAuthController();
  final _formKey = GlobalKey<FormState>();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  static const Color _primaryColor = Color(0xFF8064D8);

  static const Color _textColor = Color(0xFF29243D);
  static const Color _secondaryTextColor = Color(0xFF89849B);

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isChanging = false;
  bool _isSuccess = false;

  String? _message;
  bool _isError = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showMessage(String message, {bool isError = true}) {
    if (!mounted) return;

    setState(() {
      _message = message;
      _isError = isError;
    });
  }

  InputDecoration _decoration(
    String label,
    IconData icon, {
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

  Widget _visibilityButton(bool obscure, VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        color: _secondaryTextColor,
      ),
    );
  }

  Future<void> _changePassword() async {
    if (_isChanging || _isSuccess) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isChanging = true;
      _message = null;
    });

    try {
      if (!mounted) return;
      await _authController.changePassword(
        currentPassword: _currentPasswordController.text,
        newPassword: _newPasswordController.text,
    );

      if (!mounted) return;

      setState(() {
        _isSuccess = true;
        _isChanging = false;
      });

      _showMessage('Şifren başarıyla değiştirildi!', isError: false);
    } on AppException catch (e) {
      if (!mounted) return;

      final message = e.message.toLowerCase();

      if (message.contains('invalid login credentials')) {
        _showMessage('Mevcut şifren yanlış. Lütfen tekrar kontrol et.');
      } else if (message.contains('same_password')) {
        _showMessage('Yeni şifren mevcut şifrenle aynı olamaz.');
      } else if (message.contains('weak_password')) {
        _showMessage('Yeni şifren yeterince güçlü değil.');
      } else {
        _showMessage('Şifre değiştirilemedi: ${e.message}');
      }
    } catch (_) {
      if (!mounted) return;

      _showMessage('Beklenmeyen bir hata oluştu. Tekrar deneyin.');
    } finally {
      if (mounted) {
        setState(() {
          _isChanging = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(23),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Şifre Değiştir',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: _textColor,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isChanging
                          ? null
                          : () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                      color: _secondaryTextColor,
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                if (!_isSuccess) ...[
                  TextFormField(
                    controller: _currentPasswordController,
                    obscureText: _obscureCurrent,
                    enabled: !_isChanging,
                    decoration: _decoration(
                      'Mevcut şifre',
                      Icons.lock_outline_rounded,
                      suffixIcon: _visibilityButton(
                        _obscureCurrent,
                        () => setState(() {
                          _obscureCurrent = !_obscureCurrent;
                        }),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Mevcut şifreni gir.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _newPasswordController,
                    obscureText: _obscureNew,
                    enabled: !_isChanging,
                    decoration: _decoration(
                      'Yeni şifre',
                      Icons.lock_reset_rounded,
                      suffixIcon: _visibilityButton(
                        _obscureNew,
                        () => setState(() {
                          _obscureNew = !_obscureNew;
                        }),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Yeni şifreni gir.';
                      }

                      if (value.length < 6) {
                        return 'Şifre en az 6 karakter olmalı.';
                      }

                      if (value == _currentPasswordController.text) {
                        return 'Yeni şifre mevcut şifreden farklı olmalı.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirm,
                    enabled: !_isChanging,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _changePassword(),
                    decoration: _decoration(
                      'Yeni şifre tekrarı',
                      Icons.lock_person_outlined,
                      suffixIcon: _visibilityButton(
                        _obscureConfirm,
                        () => setState(() {
                          _obscureConfirm = !_obscureConfirm;
                        }),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Yeni şifreni tekrar gir.';
                      }

                      if (value != _newPasswordController.text) {
                        return 'Şifreler eşleşmiyor.';
                      }

                      return null;
                    },
                  ),
                ],

                if (_message != null) ...[
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: _isError
                          ? const Color(0xFFFCEBEC)
                          : const Color(0xFFE9F7EF),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _isError
                              ? Icons.error_outline_rounded
                              : Icons.check_circle_outline_rounded,
                          color: _isError
                              ? const Color(0xFFD34D59)
                              : const Color(0xFF26834A),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            _message!,
                            style: TextStyle(
                              color: _isError
                                  ? const Color(0xFF873B43)
                                  : const Color(0xFF246C40),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 22),

                if (_isSuccess)
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Tamam'),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: _isChanging
                              ? null
                              : () => Navigator.pop(context),
                          child: const Text(
                            'Vazgeç',
                            style: TextStyle(color: _secondaryTextColor),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _isChanging ? null : _changePassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryColor,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isChanging
                              ? const SizedBox(
                                  width: 21,
                                  height: 21,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Şifreyi Güncelle'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
