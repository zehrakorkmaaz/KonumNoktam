import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/auth_user.dart' as domain;

class AuthRemoteDataSource {
  final SupabaseClient client;

  AuthRemoteDataSource({required this.client});

  Future<bool> signIn({required String email, required String password}) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    return response.user != null;
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    return client.auth.signUp(email: email, password: password);
  }

  Future<void> sendPasswordResetEmail({
    required String email,
    required String redirectTo,
  }) {
    return client.auth.resetPasswordForEmail(email, redirectTo: redirectTo);
  }

  Future<void> updatePassword({required String password}) async {
    await client.auth.updateUser(UserAttributes(password: password));
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = client.auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthException('Oturum bilgisi bulunamadı.');
    }
    final response = await client.auth.signInWithPassword(
      email: email,
      password: currentPassword,
    );
    if (response.user?.id != user.id) {
      throw const AuthException('Hesap doğrulaması tamamlanamadı.');
    }
    await client.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> signOut() {
    return client.auth.signOut();
  }

  domain.AuthUser? getCurrentUser() {
    final user = client.auth.currentUser;
    return user == null
        ? null
        : domain.AuthUser(id: user.id, email: user.email);
  }
}
