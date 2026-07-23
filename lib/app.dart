import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_workspace/core/config/app_config.dart';
import 'package:team_workspace/core/di/injection.dart';
import 'package:team_workspace/core/router/app_router.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_bloc.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<AuthBloc>(),
    child: Builder(
      builder: (context) => MaterialApp.router(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: AppConfig.isDev,
        routerConfig: buildAppRouter(context.read<AuthBloc>()),
      ),
    ),
  );
}
