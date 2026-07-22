import 'package:injectable/injectable.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:team_workspace/features/auth/domain/entities/app_user.dart';
import 'package:team_workspace/features/auth/domain/repositories/auth_repository.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);
  final FirebaseAuthDatasource _dataSource;

  @override
  FutureResult<AppUser> signUp({
    required String email,
    required String password,
  }) async {
    final result = await _dataSource.signUp(email: email, password: password);
    return result.when(
      success: (model) => Result.success(model.toEntity()),
      failure: Result.failure,
    );
  }

  @override
  FutureResult<AppUser> login({
    required String email,
    required String password,
  }) async {
    final result = await _dataSource.login(email: email, password: password);
    return result.when(
      success: (model) => Result.success(model.toEntity()),
      failure: Result.failure,
    );
  }

  @override
  FutureResult<void> logout() => _dataSource.logout();

  @override
  Stream<AppUser?> getAuthState() =>
      _dataSource.authStateChanges.map((model) => model?.toEntity());
}
