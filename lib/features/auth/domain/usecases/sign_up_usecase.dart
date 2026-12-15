import '../entities/auth_sign_up_result.dart';
import '../repositories/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository repository;

  SignUpUseCase(this.repository);

  Future<AuthSignUpResult> call({
    required String email,
    required String password,
  }) {
    return repository.signUp(email: email, password: password);
  }
}
