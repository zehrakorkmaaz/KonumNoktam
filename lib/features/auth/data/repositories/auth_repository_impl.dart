import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/auth_sign_up_result.dart';
import '../../domain/entities/auth_user.dart' as domain;
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({required this.remoteDataSource});

  Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on AuthException catch (error) {
      throw AppException(error.message);
    }
  }

  @override
  domain.AuthUser? getCurrentUser() => remoteDataSource.getCurrentUser();

  @override
  Future<bool> signIn({required String email, required String password}) =>
      _guard(() => remoteDataSource.signIn(email: email, password: password));

  @override
  Future<AuthSignUpResult> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _guard(
      () => remoteDataSource.signUp(email: email, password: password),
    );

    return AuthSignUpResult(
      hasUser: response.user != null,
      hasSession: response.session != null,
    );
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    required String redirectTo,
  }) => _guard(
    () => remoteDataSource.sendPasswordResetEmail(
      email: email,
      redirectTo: redirectTo,
    ),
  );

  @override
  Future<void> updatePassword({required String password}) =>
      _guard(() => remoteDataSource.updatePassword(password: password));

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _guard(
    () => remoteDataSource.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    ),
  );

  @override
  Future<void> signOut() => _guard(remoteDataSource.signOut);
}
