import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:team_workspace/core/router/app_router.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:team_workspace/features/auth/presentation/bloc/auth_event.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_state.dart';
import 'package:team_workspace/features/task/presentation/widgets/task_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<TaskListBloc>().add(const TaskListEvent.nextPageRequested());
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Dashboard'),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () =>
              context.read<AuthBloc>().add(const AuthEvent.logoutRequested()),
        ),
      ],
    ),
    body: BlocBuilder<TaskListBloc, TaskListState>(
      builder: (context, state) => switch (state) {
        TaskListInitial() ||
        TaskListLoading() => const Center(child: CircularProgressIndicator()),
        TaskListError(:final message) => _ErrorView(message: message),
        TaskListLoaded() => _TaskListView(
          state: state,
          scrollController: _scrollController,
        ),
      },
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => context.read<TaskListBloc>().add(
            const TaskListEvent.retryRequested(),
          ),
          child: const Text('Retry'),
        ),
      ],
    ),
  );
}

class _TaskListView extends StatelessWidget {
  const _TaskListView({required this.state, required this.scrollController});

  final TaskListLoaded state;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: () {
      context.read<TaskListBloc>().add(const TaskListEvent.refreshRequested());
      return context.read<TaskListBloc>().stream.firstWhere(
        (s) => s is TaskListLoaded && !s.isRefreshing,
      );
    },
    child: state.tasks.isEmpty
        ? ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 120),
              Center(child: Text('No tasks yet')),
            ],
          )
        : ListView.builder(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount:
                state.tasks.length +
                (state.hasReachedMax && state.backgroundError == null ? 0 : 1),
            itemBuilder: (context, index) {
              if (index < state.tasks.length) {
                final task = state.tasks[index];
                final taskListBloc = context.read<TaskListBloc>();
                return TaskCard(
                  task: task,
                  onTap: () async {
                    final updated = await context.push<Task>(
                      AppRoutes.taskDetailPath(task.id),
                    );
                    if (updated != null) {
                      taskListBloc.add(TaskListEvent.taskUpdated(updated));
                    }
                  },
                );
              }
              if (state.backgroundError != null) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: TextButton(
                      onPressed: () => context.read<TaskListBloc>().add(
                        const TaskListEvent.retryRequested(),
                      ),
                      child: const Text('Retry'),
                    ),
                  ),
                );
              }
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            },
          ),
  );
}
