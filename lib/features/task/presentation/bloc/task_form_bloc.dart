import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task_params.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_state.dart';

@injectable
class TaskFormBloc extends Bloc<TaskFormEvent, TaskFormState> {
  TaskFormBloc({required this._createTask})
    : super(const TaskFormState.initial()) {
    on<TaskFormTitleChanged>(_onTitleChanged);
    on<TaskFormDescriptionChanged>(_onDescriptionChanged);
    on<TaskFormPriorityChanged>(_onPriorityChanged);
    on<TaskFormDueDateChanged>(_onDueDateChanged);
    on<TaskFormAssignedToChanged>(_onAssignedToChanged);
    on<TaskFormSubmitted>(_onSubmitted);
  }

  final CreateTask _createTask;

  void _onTitleChanged(
    TaskFormTitleChanged event,
    Emitter<TaskFormState> emit,
  ) {
    emit(state.copyWith(title: event.title, errorMessage: null));
  }

  void _onDescriptionChanged(
    TaskFormDescriptionChanged event,
    Emitter<TaskFormState> emit,
  ) {
    emit(state.copyWith(description: event.description, errorMessage: null));
  }

  void _onPriorityChanged(
    TaskFormPriorityChanged event,
    Emitter<TaskFormState> emit,
  ) {
    emit(state.copyWith(priority: event.priority));
  }

  void _onDueDateChanged(
    TaskFormDueDateChanged event,
    Emitter<TaskFormState> emit,
  ) {
    emit(state.copyWith(dueDate: event.dueDate, errorMessage: null));
  }

  void _onAssignedToChanged(
    TaskFormAssignedToChanged event,
    Emitter<TaskFormState> emit,
  ) {
    emit(state.copyWith(assignedTo: event.user));
  }

  Future<void> _onSubmitted(
    TaskFormSubmitted event,
    Emitter<TaskFormState> emit,
  ) async {
    if (state.title.trim().isEmpty) {
      emit(state.copyWith(errorMessage: 'Title is required.'));
      return;
    }
    if (state.description.trim().isEmpty) {
      emit(state.copyWith(errorMessage: 'Description is required.'));
      return;
    }
    final dueDate =
        state.dueDate ?? DateTime.now().add(const Duration(days: 1));

    emit(state.copyWith(isSubmitting: true, errorMessage: null));

    final result = await _createTask(
      CreateTaskParams(
        title: state.title.trim(),
        description: state.description.trim(),
        priority: state.priority,
        dueDate: dueDate,
        assignedTo: state.assignedTo,
      ),
    );

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(isSubmitting: false, createdTask: data));
      case ResultFailure(:final failure):
        emit(
          state.copyWith(isSubmitting: false, errorMessage: failure.message),
        );
    }
  }
}
