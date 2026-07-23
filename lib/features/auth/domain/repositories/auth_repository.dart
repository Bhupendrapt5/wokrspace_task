import 'package:team_workspace/core/entities/app_user.dart';
import 'package:team_workspace/core/result/result.dart';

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
