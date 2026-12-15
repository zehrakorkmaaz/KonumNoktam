import '../repositories/auth_repository.dart';

class SignInUseCase {
  final AuthRepository repository;

  SignInUseCase(this.repository);

  Future<bool> call({required String email, required String password}) async {
    return await repository.signIn(email: email, password: password);
  }
}
