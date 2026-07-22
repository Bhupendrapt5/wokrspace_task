import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_event.dart';

/// Temporary placeholder — will be replaced by the Tasks feature's dashboard.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Home'),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () =>
              context.read<AuthBloc>().add(const AuthEvent.logoutRequested()),
        ),
      ],
    ),
    body: const Center(child: Text('Home')),
  );
}
