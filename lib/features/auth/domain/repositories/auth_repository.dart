import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/domain/entities/app_user.dart';

abstract class AuthRepository {
  FutureResult<AppUser> signUp({
    required String email,
    required String password,
  });

  FutureResult<AppUser> login({
    required String email,
    required String password,
  });

  FutureResult<void> logout();

  Stream<AppUser?> getAuthState();
}
