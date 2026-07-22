import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_event.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_state.dart';
import 'package:team_workspace/features/auth/presentation/widgets/login_form.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late AuthBloc authBloc;

  Widget makeTestable(Widget child) => MaterialApp(
    home: Scaffold(
      body: BlocProvider<AuthBloc>.value(value: authBloc, child: child),
    ),
  );

  setUpAll(() {
    authBloc = MockAuthBloc();
    registerFallbackValue(const AuthEvent.logoutRequested());
    when(() => authBloc.state).thenReturn(const AuthState.initial());
  });

  group('Login form test', () {
    testWidgets('shows required field validation and does not dispatch login', (
      tester,
    ) async {
      await tester.pumpWidget(makeTestable(const LoginForm()));

      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);

      verifyNever(() => authBloc.add(any()));
    });
    testWidgets('Enter valid email', (tester) async {
      await tester.pumpWidget(makeTestable(const LoginForm()));
      await tester.enterText(find.byType(TextFormField).at(0), 'notanemail');
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(find.text('Enter a valid email'), findsOneWidget);

      verifyNever(() => authBloc.add(any()));
    });
    testWidgets('shows snackbar when auth fails', (tester) async {
      whenListen(
        authBloc,
        Stream.value(const AuthState.error('Incorrect email or password.')),
        initialState: const AuthState.initial(),
      );

      await tester.pumpWidget(makeTestable(const LoginForm()));
      await tester.pump();

      expect(find.text('Incorrect email or password.'), findsOneWidget);

      verifyNever(() => authBloc.add(any()));
    });
  });
}
