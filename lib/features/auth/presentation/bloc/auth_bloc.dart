import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/domain/entities/app_user.dart';
import 'package:team_workspace/features/auth/domain/usecases/get_auth_state.dart';
import 'package:team_workspace/features/auth/domain/usecases/login.dart';
import 'package:team_workspace/features/auth/domain/usecases/logout.dart';
import 'package:team_workspace/features/auth/domain/usecases/sign_up.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_event.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._login,
    required this._signUp,
    required this._logout,
    required this._getAuthState,
  }) : super(const AuthState.initial()) {
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthSignUpRequested>(_onSignUpRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthUserChanged>(_onUserChanged);
    _authStateSubscription = _getAuthState().listen(
      (user) => add(AuthEvent.userChanged(user)),
    );
  }
  final Login _login;
  final SignUp _signUp;
  final Logout _logout;
  final GetAuthState _getAuthState;
  late final StreamSubscription<AppUser?> _authStateSubscription;

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _login(email: event.email, password: event.password);
    result.when(
      success: (_) {},
      failure: (failure) => emit(AuthState.error(failure.message)),
    );
  }

  Future<void> _onSignUpRequested(
    AuthSignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    final result = await _signUp(email: event.email, password: event.password);
    result.when(
      success: (_) {},
      failure: (failure) => emit(AuthState.error(failure.message)),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _logout();
    result.when(
      success: (_) {},
      failure: (failure) => emit(AuthState.error(failure.message)),
    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    final user = event.user;
    emit(
      user == null
          ? const AuthState.unauthenticated()
          : AuthState.authenticated(user),
    );
  }

  @override
  Future<void> close() {
    _authStateSubscription.cancel();
    return super.close();
  }
}
