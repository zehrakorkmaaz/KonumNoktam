
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/change_password_usecase.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/send_password_reset_usecase.dart';
import '../../features/auth/domain/usecases/sign_in_usecase.dart';
import '../../features/auth/domain/usecases/sign_out_usecase.dart';
import '../../features/auth/domain/usecases/sign_up_usecase.dart';
import '../../features/auth/domain/usecases/update_password_usecase.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';

class AuthDependencies {
  AuthDependencies._();

  static final AuthRepository _repository = AuthRepositoryImpl(
    remoteDataSource: AuthRemoteDataSource(
      client: Supabase.instance.client,
    ),
  );

  static AuthController createAuthController() {
    return AuthController(
      signInUseCase: SignInUseCase(_repository),
      signUpUseCase: SignUpUseCase(_repository),
      sendPasswordResetUseCase: SendPasswordResetUseCase(_repository),
      updatePasswordUseCase: UpdatePasswordUseCase(_repository),
      changePasswordUseCase: ChangePasswordUseCase(_repository),
      signOutUseCase: SignOutUseCase(_repository),
    );
  }

  static GetCurrentUserUseCase createGetCurrentUserUseCase() {
    return GetCurrentUserUseCase(_repository);
  }
}
