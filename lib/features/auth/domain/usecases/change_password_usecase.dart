import '../repositories/auth_repository.dart';

class ChangePasswordUseCase {
  ChangePasswordUseCase(this.repository);
  final AuthRepository repository;
  Future<void> call({
    required String currentPassword,
    required String newPassword,
  }) => repository.changePassword(
    currentPassword: currentPassword,
    newPassword: newPassword,
  );
}
