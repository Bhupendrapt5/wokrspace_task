import 'package:injectable/injectable.dart';

import 'package:team_workspace/features/auth/domain/entities/app_user.dart';
import 'package:team_workspace/features/auth/domain/repositories/auth_repository.dart';

@injectable
class GetAuthState {
  GetAuthState(this._repository);
  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.getAuthState();
}
