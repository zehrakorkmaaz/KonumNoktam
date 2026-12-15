import '../entities/auth_sign_up_result.dart';
import '../entities/auth_user.dart';

abstract class AuthRepository {
  AuthUser? getCurrentUser();
  Future<bool> signIn({required String email, required String password});

  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail({
    required String email,
    required String redirectTo,
  });

  Future<void> updatePassword({required String password});
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> signOut();
}
