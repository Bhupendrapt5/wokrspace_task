import 'package:injectable/injectable.dart';

import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/domain/repositories/auth_repository.dart';

@injectable
class Logout {
  Logout(this._repository);
  final AuthRepository _repository;

  FutureResult<void> call() => _repository.logout();
}
