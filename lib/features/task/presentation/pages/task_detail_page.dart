import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:team_workspace/core/router/app_router.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_state.dart';
import 'package:team_workspace/features/task/presentation/widgets/priority_chip.dart';
import 'package:team_workspace/features/task/presentation/widgets/status_chip.dart';

class TaskDetailPage extends StatelessWidget {
  const TaskDetailPage({super.key});

  @override
  Widget build(BuildContext context) => PopScope<Task?>(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) {
        return;
      }
      final state = context.read<TaskDetailBloc>().state;
      context.pop(state is TaskDetailLoaded ? state.task : null);
    },
    child: BlocConsumer<TaskDetailBloc, TaskDetailState>(
      listener: (context, state) {
        if (state is TaskDetailLoaded && state.updateError != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.updateError!)));
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: const Text('Task Details'),
          actions: [
            if (state is TaskDetailLoaded)
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () async {
                  final taskDetailBloc = context.read<TaskDetailBloc>();
                  final updated = await context.push<Task>(
                    AppRoutes.createTask,
                    extra: state.task,
                  );
                  if (updated != null) {
                    taskDetailBloc.add(TaskDetailEvent.taskUpdated(updated));
                  }
                },
              ),
          ],
        ),
        body: switch (state) {
          TaskDetailInitial() || TaskDetailLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          TaskDetailError(:final message) => _ErrorView(message: message),
          TaskDetailLoaded() => _TaskDetailView(state: state),
        },
      ),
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
          onPressed: () => context.read<TaskDetailBloc>().add(
            const TaskDetailEvent.retryRequested(),
          ),
          child: const Text('Retry'),
        ),
      ],
    ),
  );
}

class _TaskDetailView extends StatelessWidget {
  const _TaskDetailView({required this.state});

  final TaskDetailLoaded state;

  @override
  Widget build(BuildContext context) {
    final task = state.task;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              PriorityChip(priority: task.priority),
            ],
          ),
          const SizedBox(height: 16),
          Text(task.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          _DetailRow(
            label: 'Due date',
            value: DateFormat.yMMMd().format(task.dueDate),
          ),
          const SizedBox(height: 12),
          _DetailRow(
            label: 'Assigned to',
            value:
                task.assignedTo?.displayName ??
                task.assignedTo?.email ??
                'Unassigned',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 96,
                child: Text(
                  'Status',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              StatusChip(status: task.status),
            ],
          ),
          const SizedBox(height: 32),
          _ActionButton(task: task, isUpdating: state.isUpdating),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 96,
        child: Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
      Expanded(child: Text(value)),
    ],
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.task, required this.isUpdating});

  final Task task;
  final bool isUpdating;

  @override
  Widget build(BuildContext context) {
    const spinner = SizedBox(
      width: 16,
      height: 16,
      child: CircularProgressIndicator(strokeWidth: 2),
    );

    if (task.status != TaskStatus.completed) {
      return ElevatedButton.icon(
        onPressed: isUpdating
            ? null
            : () => context.read<TaskDetailBloc>().add(
                const TaskDetailEvent.markCompletedRequested(),
              ),
        icon: isUpdating ? spinner : const Icon(Icons.check),
        label: const Text('Mark Complete'),
      );
    }

    return OutlinedButton.icon(
      onPressed: isUpdating ? null : () => _showReopenChooser(context),
      icon: isUpdating ? spinner : const Icon(Icons.replay),
      label: const Text('Reopen'),
    );
  }

  Future<void> _showReopenChooser(BuildContext context) async {
    final bloc = context.read<TaskDetailBloc>();
    final target = await showModalBottomSheet<TaskStatus>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Pending'),
              onTap: () => Navigator.of(context).pop(TaskStatus.pending),
            ),
            ListTile(
              title: const Text('In Progress'),
              onTap: () => Navigator.of(context).pop(TaskStatus.inProgress),
            ),
          ],
        ),
      ),
    );

    if (target != null) {
      bloc.add(TaskDetailEvent.reopenRequested(target));
    }
  }
}
