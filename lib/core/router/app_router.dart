import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:team_workspace/core/di/injection.dart';
import 'package:team_workspace/core/router/go_router_refresh_stream.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_state.dart';
import 'package:team_workspace/features/auth/presentation/pages/auth_page.dart';
import 'package:team_workspace/features/auth/presentation/pages/splash_page.dart';
import 'package:team_workspace/features/auth/presentation/widgets/login_form.dart';
import 'package:team_workspace/features/auth/presentation/widgets/signup_form.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_event.dart';
import 'package:team_workspace/features/task/presentation/pages/dashboard_page.dart';
import 'package:team_workspace/features/task/presentation/pages/task_detail_page.dart';
import 'package:team_workspace/features/task/presentation/pages/task_form_page.dart';

abstract class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String signUp = '/signup';
  static const String home = '/home';
  static const String createTask = '/home/create-task';
  static const String taskDetail = '/home/task/:id';

  static String taskDetailPath(String id) => '/home/task/$id';
}

GoRouter buildAppRouter(AuthBloc authBloc) => GoRouter(
  initialLocation: AppRoutes.splash,
  refreshListenable: GoRouterRefreshStream(authBloc.stream),
  redirect: (context, state) {
    final isOnAuthPage =
        state.matchedLocation == AppRoutes.login ||
        state.matchedLocation == AppRoutes.signUp;

    return switch (authBloc.state) {
      AuthInitial() => null,
      AuthLoading() => null,
      AuthError() => null,
      AuthAuthenticated() =>
        state.matchedLocation == AppRoutes.home ? null : AppRoutes.home,
      AuthUnauthenticated() => isOnAuthPage ? null : AppRoutes.login,
    };
  },
  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) =>
          const AuthPage(title: 'Log In', child: LoginForm()),
    ),
    GoRoute(
      path: AppRoutes.signUp,
      builder: (context, state) =>
          const AuthPage(title: 'Sign Up', child: SignUpForm()),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            getIt<TaskListBloc>()..add(const TaskListEvent.started()),
        child: const DashboardPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.createTask,
      builder: (context, state) => BlocProvider(
        create: (_) => getIt<TaskFormBloc>(),
        child: TaskFormPage(initialTask: state.extra as Task?),
      ),
    ),
    GoRoute(
      path: AppRoutes.taskDetail,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            getIt<TaskDetailBloc>()
              ..add(TaskDetailEvent.started(state.pathParameters['id']!)),
        child: const TaskDetailPage(),
      ),
    ),
  ],
);
