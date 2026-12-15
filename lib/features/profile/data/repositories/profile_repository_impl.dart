import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this.dataSource);
  final ProfileRemoteDataSource dataSource;

  Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on PostgrestException catch (error) {
      throw AppException(error.message);
    }
  }

  @override
  Future<Map<String, dynamic>?> getProfile() => _guard(dataSource.getProfile);
  @override
  Future<void> saveProfile({
    required String name,
    required String phone,
    required String avatarIcon,
  }) => _guard(
    () => dataSource.saveProfile(
      name: name,
      phone: phone,
      avatarIcon: avatarIcon,
    ),
  );
}
