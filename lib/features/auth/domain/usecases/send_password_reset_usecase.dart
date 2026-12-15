import '../repositories/auth_repository.dart';

class SendPasswordResetUseCase {
  final AuthRepository repository;

  SendPasswordResetUseCase(this.repository);

  Future<void> call({required String email, required String redirectTo}) {
    return repository.sendPasswordResetEmail(
      email: email,
      redirectTo: redirectTo,
    );
  }
}
