import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/save_profile_usecase.dart';

class ProfileController {
  final GetProfileUseCase getProfileUseCase;
  final SaveProfileUseCase saveProfileUseCase;

  ProfileController({
    required this.getProfileUseCase,
    required this.saveProfileUseCase,
  });

  Future<Map<String, dynamic>?> getProfile() {
    return getProfileUseCase();
  }

  Future<void> saveProfile({
    required String name,
    required String phone,
    required String avatarIcon,
  }) {
    return saveProfileUseCase(
      name: name,
      phone: phone,
      avatarIcon: avatarIcon,
    );
  }
}