import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:team_workspace/core/router/app_router.dart';
import 'package:team_workspace/core/theme/app_sizes.dart';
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
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  TaskStatus? _selectedStatus;
  Priority? _selectedPriority;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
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

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<TaskListBloc>().add(
          TaskListEvent.searchQueryChanged(query),
        );
      }
    });
  }

  void _onStatusSelected(TaskStatus? status) {
    setState(() {
      _selectedStatus = status;
    });
    context.read<TaskListBloc>().add(TaskListEvent.statusFilterChanged(status));
  }

  void _onPrioritySelected(Priority? priority) {
    setState(() {
      _selectedPriority = priority;
    });
    context.read<TaskListBloc>().add(
      TaskListEvent.priorityFilterChanged(priority),
    );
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
    body: Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppSizes.lg,
            AppSizes.sm,
            AppSizes.lg,
            AppSizes.xs,
          ),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
              contentPadding: EdgeInsets.symmetric(
                vertical: AppSizes.sm,
                horizontal: AppSizes.lg,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.lg,
            vertical: AppSizes.xs,
          ),
          child: Row(
            children: [
              Text(
                'Status:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppSizes.fontSm,
                ),
              ),
              SizedBox(width: AppSizes.sm),
              FilterChip(
                label: const Text('All'),
                selected: _selectedStatus == null,
                onSelected: (_) => _onStatusSelected(null),
              ),
              SizedBox(width: AppSizes.xs),
              FilterChip(
                label: const Text('Pending'),
                selected: _selectedStatus == TaskStatus.pending,
                onSelected: (_) => _onStatusSelected(TaskStatus.pending),
              ),
              SizedBox(width: AppSizes.xs),
              FilterChip(
                label: const Text('In Progress'),
                selected: _selectedStatus == TaskStatus.inProgress,
                onSelected: (_) => _onStatusSelected(TaskStatus.inProgress),
              ),
              SizedBox(width: AppSizes.xs),
              FilterChip(
                label: const Text('Completed'),
                selected: _selectedStatus == TaskStatus.completed,
                onSelected: (_) => _onStatusSelected(TaskStatus.completed),
              ),
              SizedBox(width: AppSizes.lg),
              Text(
                'Priority:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: AppSizes.fontSm,
                ),
              ),
              SizedBox(width: AppSizes.sm),
              FilterChip(
                label: const Text('All'),
                selected: _selectedPriority == null,
                onSelected: (_) => _onPrioritySelected(null),
              ),
              SizedBox(width: AppSizes.xs),
              FilterChip(
                label: const Text('High'),
                selected: _selectedPriority == Priority.high,
                onSelected: (_) => _onPrioritySelected(Priority.high),
              ),
              SizedBox(width: AppSizes.xs),
              FilterChip(
                label: const Text('Medium'),
                selected: _selectedPriority == Priority.medium,
                onSelected: (_) => _onPrioritySelected(Priority.medium),
              ),
              SizedBox(width: AppSizes.xs),
              FilterChip(
                label: const Text('Low'),
                selected: _selectedPriority == Priority.low,
                onSelected: (_) => _onPrioritySelected(Priority.low),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: BlocBuilder<TaskListBloc, TaskListState>(
            builder: (context, state) => switch (state) {
              TaskListInitial() || TaskListLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              TaskListError(:final message) => _ErrorView(message: message),
              TaskListLoaded() => _TaskListView(
                state: state,
                scrollController: _scrollController,
              ),
            },
          ),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton(
      child: const Icon(Icons.add),
      onPressed: () async {
        final created = await context.push<Task>(AppRoutes.createTask);
        if (created != null && context.mounted) {
          context.read<TaskListBloc>().add(
            const TaskListEvent.refreshRequested(),
          );
        }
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
        SizedBox(height: AppSizes.md),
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
            children: [
              SizedBox(height: AppSizes.emptyListTop),
              const Center(child: Text('No tasks found')),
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
                  padding: EdgeInsets.all(AppSizes.lg),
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
              return Padding(
                padding: EdgeInsets.all(AppSizes.lg),
                child: const Center(child: CircularProgressIndicator()),
              );
            },
          ),
  );
}
