import '../repositories/profile_repository.dart';

class GetProfileUseCase {
  GetProfileUseCase(this.repository);
  final ProfileRepository repository;
  Future<Map<String, dynamic>?> call() => repository.getProfile();
}
