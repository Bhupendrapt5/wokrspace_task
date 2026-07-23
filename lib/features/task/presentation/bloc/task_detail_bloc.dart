import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/get_task_by_id.dart';
import 'package:team_workspace/features/task/domain/usecases/toggle_task_status.dart';
import 'package:team_workspace/features/task/domain/usecases/toggle_task_status_params.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_detail_state.dart';

@injectable
class TaskDetailBloc extends Bloc<TaskDetailEvent, TaskDetailState> {
  TaskDetailBloc({required this._getTaskById, required this._toggleTaskStatus})
    : super(const TaskDetailState.initial()) {
    on<TaskDetailStarted>(_onStarted);
    on<TaskDetailMarkCompletedRequested>(_onMarkCompletedRequested);
    on<TaskDetailReopenRequested>(_onReopenRequested);
    on<TaskDetailTaskUpdated>(_onTaskUpdated);
    on<TaskDetailRetryRequested>(_onRetryRequested);
  }

  final GetTaskById _getTaskById;
  final ToggleTaskStatus _toggleTaskStatus;
  String? _taskId;

  Future<void> _onStarted(
    TaskDetailStarted event,
    Emitter<TaskDetailState> emit,
  ) async {
    _taskId = event.taskId;
    emit(const TaskDetailState.loading());
    await _fetchTask(event.taskId, emit);
  }

  Future<void> _onMarkCompletedRequested(
    TaskDetailMarkCompletedRequested event,
    Emitter<TaskDetailState> emit,
  ) => _changeStatus(TaskStatus.completed, emit);

  Future<void> _onReopenRequested(
    TaskDetailReopenRequested event,
    Emitter<TaskDetailState> emit,
  ) => _changeStatus(event.targetStatus, emit);

  void _onTaskUpdated(
    TaskDetailTaskUpdated event,
    Emitter<TaskDetailState> emit,
  ) {
    emit(TaskDetailState.loaded(task: event.task));
  }

  Future<void> _onRetryRequested(
    TaskDetailRetryRequested event,
    Emitter<TaskDetailState> emit,
  ) async {
    final id = _taskId;
    if (id == null) {
      return;
    }
    emit(const TaskDetailState.loading());
    await _fetchTask(id, emit);
  }

  Future<void> _fetchTask(String id, Emitter<TaskDetailState> emit) async {
    final result = await _getTaskById(id);
    switch (result) {
      case Success(:final data):
        emit(TaskDetailState.loaded(task: data));
      case ResultFailure(:final failure):
        emit(TaskDetailState.error(failure.message));
    }
  }

  Future<void> _changeStatus(
    TaskStatus target,
    Emitter<TaskDetailState> emit,
  ) async {
    final current = state;
    if (current is! TaskDetailLoaded || current.isUpdating) {
      return;
    }

    final previousTask = current.task;
    emit(
      TaskDetailState.loaded(
        task: previousTask.copyWith(status: target),
        isUpdating: true,
      ),
    );

    final result = await _toggleTaskStatus(
      ToggleTaskStatusParams(taskID: previousTask.id, newStatus: target),
    );

    switch (result) {
      case Success(:final data):
        emit(TaskDetailState.loaded(task: data));
      case ResultFailure(:final failure):
        emit(
          TaskDetailState.loaded(
            task: previousTask,
            updateError: failure.message,
          ),
        );
    }
  }
}
