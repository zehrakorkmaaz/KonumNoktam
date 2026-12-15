
import '../../domain/entities/auth_sign_up_result.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/send_password_reset_usecase.dart';
import '../../domain/usecases/update_password_usecase.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';

class AuthController {
  final SignInUseCase signInUseCase;
  final SignUpUseCase signUpUseCase;
  final SendPasswordResetUseCase sendPasswordResetUseCase;
  final UpdatePasswordUseCase updatePasswordUseCase;
  final ChangePasswordUseCase changePasswordUseCase;
  final SignOutUseCase signOutUseCase;

  AuthController({
    required this.signInUseCase,
    required this.signUpUseCase,
    required this.sendPasswordResetUseCase,
    required this.updatePasswordUseCase,
    required this.changePasswordUseCase,
    required this.signOutUseCase,
  });

  Future<bool> signIn({
    required String email,
    required String password,
  }) {
    return signInUseCase(email: email, password: password);
  }

  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  }) {
    return signUpUseCase(email: email, password: password);
  }

  Future<void> sendPasswordResetEmail({
    required String email,
    required String redirectTo,
  }) {
    return sendPasswordResetUseCase(
      email: email,
      redirectTo: redirectTo,
    );
  }

  Future<void> updatePassword({required String password}) {
    return updatePasswordUseCase(password: password);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return changePasswordUseCase(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> signOut() {
    return signOutUseCase();
  }
}
