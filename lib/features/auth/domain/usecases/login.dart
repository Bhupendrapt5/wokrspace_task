import 'package:injectable/injectable.dart';

import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/domain/entities/app_user.dart';
import 'package:team_workspace/features/auth/domain/repositories/auth_repository.dart';

@injectable
class Login {
  Login(this._repository);
  final AuthRepository _repository;

  FutureResult<AppUser> call({
    required String email,
    required String password,
  }) => _repository.login(email: email, password: password);
}
