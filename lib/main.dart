
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/reset_password_screen.dart';
import 'core/config/supabase_config.dart';

final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

StreamSubscription<AuthState>? authSubscription;

bool passwordRecoveryPending = false;
bool isRecoveryScreenOpen = false;

void openResetPasswordScreen() {
  if (isRecoveryScreenOpen) return;

  isRecoveryScreenOpen = true;

  WidgetsBinding.instance.addPostFrameCallback((_) {
    final navigator = navigatorKey.currentState;

    if (navigator == null) {
      isRecoveryScreenOpen = false;
      return;
    }

    navigator.push(
      MaterialPageRoute(
        builder: (_) => const ResetPasswordScreen(),
      ),
    ).then((_) {
      isRecoveryScreenOpen = false;
    });
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseConfig.initialize();

  final auth = Supabase.instance.client.auth;

  // Önce dinleyiciyi kuruyoruz.
  authSubscription = auth.onAuthStateChange.listen(
    (data) {
      debugPrint('SUPABASE AUTH EVENT: ${data.event}');
      debugPrint('OTURUM VAR MI: ${data.session != null}');

      if (data.event == AuthChangeEvent.passwordRecovery) {
        passwordRecoveryPending = true;
        openResetPasswordScreen();
      }
    },
    onError: (error) {
      debugPrint('SUPABASE AUTH HATASI: $error');
    },
  );

  // Web'de gelen PKCE kodunu kendimiz işliyoruz.
  if (kIsWeb && Uri.base.queryParameters.containsKey('code')) {
    try {
      debugPrint('ŞİFRE SIFIRLAMA KODU ALGILANDI.');

      final response = await auth.getSessionFromUrl(Uri.base);

      debugPrint('YÖNLENDİRME TÜRÜ: ${response.redirectType}');
      debugPrint('OTURUM OLUŞTU: ${response.session.user.email != null}');

      if (response.redirectType.toString().contains('passwordRecovery')) {
  passwordRecoveryPending = true;
}
    } catch (error) {
      debugPrint('KOD OTURUMA DÖNÜŞTÜRÜLEMEDİ: $error');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF8064D8);

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Mobil Konum Kaydetme',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F5FC),
        useMaterial3: true,
      ),
      home: const MyHomePage(
        title: 'Mobil Konum Kaydetme',
      ),
      builder: (context, child) {
        if (passwordRecoveryPending) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (passwordRecoveryPending) {
              passwordRecoveryPending = false;
              openResetPasswordScreen();
            }
          });
        }

        return child!;
      },
    );
  }
}


class MyHomePage extends StatelessWidget {
  const MyHomePage({
    super.key,
    required this.title,
  });

  final String title;

  static const Color _primaryColor = Color(0xFF8064D8);
  static const Color _darkPurple = Color(0xFF57439D);
  static const Color _pageColor = Color(0xFFF7F5FC);
  static const Color _textColor = Color(0xFF29243D);
  static const Color _secondaryTextColor = Color(0xFF89849B);

  void _openLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  void _openRegister(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RegisterScreen(),
      ),
    );
  }

  Widget _buildLogo() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 170,
          height: 170,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _primaryColor.withValues(alpha: 0.06),
          ),
        ),
        Container(
          width: 135,
          height: 135,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _primaryColor.withValues(alpha: 0.09),
          ),
        ),
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF9B82EA),
                Color(0xFF7053C5),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: _primaryColor.withValues(alpha: 0.25),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.location_on_rounded,
            color: Colors.white,
            size: 57,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: () => _openLogin(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: _primaryColor.withValues(alpha: 0.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Giriş Yap',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 9),
            Icon(
              Icons.arrow_forward_rounded,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: () => _openRegister(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: _darkPurple,
          backgroundColor: Colors.white,
          side: const BorderSide(
            color: Color(0xFFE5DDF7),
            width: 1.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_add_alt_1_rounded,
              size: 19,
            ),
            SizedBox(width: 9),
            Text(
              'Yeni Hesap Oluştur',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(
    IconData icon,
    String text,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 17,
          color: _primaryColor,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            color: _secondaryTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 25,
              vertical: 30,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 430,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildLogo(),

                  const SizedBox(height: 30),

                  const Text(
                    'Konumların,\nher zaman yanında.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 31,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: _textColor,
                      letterSpacing: -0.7,
                    ),
                  ),

                  const SizedBox(height: 13),

                  const Text(
                    'Önemli yerlerini kolayca seç, kaydet ve istediğin zaman tekrar ulaş.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.65,
                      color: _secondaryTextColor,
                    ),
                  ),

                  const SizedBox(height: 35),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF55418B)
                              .withValues(alpha: 0.055),
                          blurRadius: 22,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Hemen başlayalım',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: _textColor,
                          ),
                        ),

                        const SizedBox(height: 7),

                        const Text(
                          'Hesabına giriş yap veya ücretsiz hesap oluştur.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: _secondaryTextColor,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 23),

                        _buildLoginButton(context),

                        const SizedBox(height: 13),

                        _buildRegisterButton(context),
                      ],
                    ),
                  ),

                  const SizedBox(height: 27),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 20,
                    runSpacing: 12,
                    children: [
                      _buildFeatureItem(
                        Icons.map_outlined,
                        'Harita üzerinden seç',
                      ),
                      _buildFeatureItem(
                        Icons.bookmark_outline_rounded,
                        'Konumlarını kaydet',
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'KONUM YÖNETİMİ • KOLAY • GÜVENLİ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFAAA3BA),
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
