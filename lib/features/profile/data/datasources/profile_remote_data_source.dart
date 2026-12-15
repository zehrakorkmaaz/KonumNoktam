import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/app_exception.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this.client);
  final SupabaseClient client;

  String _userId() {
  final user = client.auth.currentUser;

  if (user == null) {
    throw const AppException('Oturum açmanız gerekiyor.');
  }

  return user.id;
}

  Future<Map<String, dynamic>?> getProfile() async {
    final id = _userId();
    final result = await client
        .from('profiles')
        .select('full_name, phone, avatar_icon')
        .eq('id', id)
        .maybeSingle();
    return result == null ? null : Map<String, dynamic>.from(result);
  }

  Future<void> saveProfile({
    required String name,
    required String phone,
    required String avatarIcon,
  }) async {
    final id = _userId();
    await client.from('profiles').upsert({
      'id': id,
      'full_name': name,
      'phone': phone,
      'avatar_icon': avatarIcon,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
