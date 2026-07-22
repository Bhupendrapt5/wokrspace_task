import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/features/auth/domain/entities/app_user.dart';

part 'auth_event.freezed.dart';

@freezed
sealed class AuthEvent with _$AuthEvent {
  const factory AuthEvent.loginRequested({
    required String email,
    required String password,
  }) = AuthLoginRequested;
  const factory AuthEvent.signUpRequested({
    required String email,
    required String password,
  }) = AuthSignUpRequested;
  const factory AuthEvent.logoutRequested() = AuthLogoutRequested;
  const factory AuthEvent.userChanged(AppUser? user) = AuthUserChanged;
}
