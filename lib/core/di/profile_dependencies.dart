
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/profile/data/datasources/profile_remote_data_source.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/usecases/get_profile_usecase.dart';
import '../../features/profile/domain/usecases/save_profile_usecase.dart';
import '../../features/profile/presentation/controllers/profile_controller.dart';

class ProfileDependencies {
  ProfileDependencies._();

  static final _repository = ProfileRepositoryImpl(
    ProfileRemoteDataSource(Supabase.instance.client),
  );

  static final _getProfileUseCase = GetProfileUseCase(_repository);
  static final _saveProfileUseCase = SaveProfileUseCase(_repository);

  static ProfileController createProfileController() {
    return ProfileController(
      getProfileUseCase: _getProfileUseCase,
      saveProfileUseCase: _saveProfileUseCase,
    );
  }
}
