import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:team_workspace/core/result/failure.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/domain/entities/app_user.dart';
import 'package:team_workspace/features/auth/domain/usecases/get_auth_state.dart';
import 'package:team_workspace/features/auth/domain/usecases/login.dart';
import 'package:team_workspace/features/auth/domain/usecases/logout.dart';
import 'package:team_workspace/features/auth/domain/usecases/sign_up.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_event.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_state.dart';

class MockLogin extends Mock implements Login {}

class MockSignUp extends Mock implements SignUp {}

class MockLogout extends Mock implements Logout {}

class MockGetAuthState extends Mock implements GetAuthState {}

const testUser = AppUser(id: '1', email: 'test@test.com', displayName: 'Test');

void main() {
  late MockLogin mockLogin;
  late MockSignUp mockSignUp;
  late MockLogout mockLogout;
  late MockGetAuthState mockGetAuthState;

  setUp(() {
    mockLogin = MockLogin();
    mockSignUp = MockSignUp();
    mockLogout = MockLogout();
    mockGetAuthState = MockGetAuthState();
    when(
      () => mockGetAuthState(),
    ).thenAnswer((_) => const Stream<AppUser?>.empty());
  });

  AuthBloc buildBloc() => AuthBloc(
    login: mockLogin,
    signUp: mockSignUp,
    logout: mockLogout,
    getAuthState: mockGetAuthState,
  );

  group('AuthLoginRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [loading] only on success',
      setUp: () {
        when(
          () => mockLogin(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => const Result.success(testUser));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        const AuthEvent.loginRequested(
          email: 'test@test.com',
          password: 'password123',
        ),
      ),
      expect: () => [const AuthState.loading()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [loading, error] on failure',
      setUp: () {
        when(
          () => mockLogin(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer(
          (_) async => const Result.failure(
            Failure.auth('Incorrect email or password.'),
          ),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        const AuthEvent.loginRequested(
          email: 'test@test.com',
          password: 'wrong-password',
        ),
      ),
      expect: () => [
        const AuthState.loading(),
        const AuthState.error('Incorrect email or password.'),
      ],
    );
  });

  group('AuthSignUpRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [loading] only on success',
      setUp: () {
        when(
          () => mockSignUp(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer((_) async => const Result.success(testUser));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        const AuthEvent.signUpRequested(
          email: 'test@test.com',
          password: 'password123',
        ),
      ),
      expect: () => [const AuthState.loading()],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [ error] on failure',
      setUp: () {
        when(
          () => mockSignUp(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenAnswer(
          (_) async =>
              const Result.failure(Failure.auth('Email cannot be empty.')),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        const AuthEvent.signUpRequested(email: 'test@test.com', password: ''),
      ),
      expect: () => [
        const AuthState.loading(),
        const AuthState.error('Email cannot be empty.'),
      ],
    );
  });

  group('AuthLogutRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [ error] on failure',
      setUp: () {
        when(() => mockLogout()).thenAnswer(
          (_) async =>
              const Result.failure(Failure.auth('Something went wrong')),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const AuthEvent.logoutRequested()),
      expect: () => [const AuthState.error('Something went wrong')],
    );
  });

  group('AuthUserChanged', () {
    blocTest<AuthBloc, AuthState>(
      'emits [authenticated] on valid user',

      build: buildBloc,
      act: (bloc) => bloc.add(const AuthEvent.userChanged(testUser)),
      expect: () => [const AuthState.authenticated(testUser)],
    );
    blocTest<AuthBloc, AuthState>(
      'emits [unauthenticated] on null user',

      build: buildBloc,
      act: (bloc) => bloc.add(const AuthEvent.userChanged(null)),
      expect: () => [const AuthState.unauthenticated()],
    );
  });
}
