abstract class ProfileRepository {
  Future<Map<String, dynamic>?> getProfile();
  Future<void> saveProfile({
    required String name,
    required String phone,
    required String avatarIcon,
  });
}
