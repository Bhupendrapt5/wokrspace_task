import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:team_workspace/core/widgets/app_text_field.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_state.dart';

class TaskFormPage extends StatefulWidget {
  const TaskFormPage({super.key, this.initialTask});

  final Task? initialTask;

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.initialTask?.title ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.initialTask?.description ?? '',
    );
    _selectedDate =
        widget.initialTask?.dueDate ??
        DateTime.now().add(const Duration(days: 1));

    if (widget.initialTask != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<TaskFormBloc>().add(
            TaskFormEvent.initialized(widget.initialTask),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
      if (mounted) {
        context.read<TaskFormBloc>().add(TaskFormEvent.dueDateChanged(picked));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.initialTask != null ? 'Edit Task' : 'Create New Task'),
    ),
    body: BlocListener<TaskFormBloc, TaskFormState>(
      listener: (context, state) {
        if (state.createdTask != null) {
          Navigator.of(context).pop(state.createdTask);
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _titleController,
                labelText: 'Task Title *',
                onChanged: (value) => context.read<TaskFormBloc>().add(
                  TaskFormEvent.titleChanged(value),
                ),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _descriptionController,
                labelText: 'Description *',
                maxLines: 4,
                onChanged: (value) => context.read<TaskFormBloc>().add(
                  TaskFormEvent.descriptionChanged(value),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Priority',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              BlocBuilder<TaskFormBloc, TaskFormState>(
                buildWhen: (p, c) => p.priority != c.priority,
                builder: (context, state) => Row(
                  children: Priority.values
                      .map(
                        (priority) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(priority.name.toUpperCase()),
                            selected: state.priority == priority,
                            onSelected: (selected) {
                              if (selected) {
                                context.read<TaskFormBloc>().add(
                                  TaskFormEvent.priorityChanged(priority),
                                );
                              }
                            },
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              if (widget.initialTask != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'Status',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                BlocBuilder<TaskFormBloc, TaskFormState>(
                  buildWhen: (p, c) => p.status != c.status,
                  builder: (context, state) => Row(
                    children: TaskStatus.values
                        .map(
                          (status) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(status.name.toUpperCase()),
                              selected: state.status == status,
                              onSelected: (selected) {
                                if (selected) {
                                  context.read<TaskFormBloc>().add(
                                    TaskFormEvent.statusChanged(status),
                                  );
                                }
                              },
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Due Date: ${DateFormat.yMMMd().format(_selectedDate)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Change'),
                    onPressed: _pickDate,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              BlocBuilder<TaskFormBloc, TaskFormState>(
                buildWhen: (p, c) => p.isSubmitting != c.isSubmitting,
                builder: (context, state) => ElevatedButton(
                  onPressed: state.isSubmitting
                      ? null
                      : () {
                          context.read<TaskFormBloc>().add(
                            const TaskFormEvent.submitted(),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: state.isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          widget.initialTask != null
                              ? 'Update Task'
                              : 'Create Task',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
