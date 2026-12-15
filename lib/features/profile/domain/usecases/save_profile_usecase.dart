import '../repositories/profile_repository.dart';

class SaveProfileUseCase {
  SaveProfileUseCase(this.repository);
  final ProfileRepository repository;
  Future<void> call({
    required String name,
    required String phone,
    required String avatarIcon,
  }) =>
      repository.saveProfile(name: name, phone: phone, avatarIcon: avatarIcon);
}
