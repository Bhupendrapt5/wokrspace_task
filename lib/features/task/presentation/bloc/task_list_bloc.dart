import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/get_tasks.dart';
import 'package:team_workspace/features/task/domain/usecases/get_tasks_params.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_list_state.dart';

enum _PendingOperation { nextPage, refresh }

@injectable
class TaskListBloc extends Bloc<TaskListEvent, TaskListState> {
  TaskListBloc({required this._getTasks})
    : super(const TaskListState.initial()) {
    on<TaskListStarted>(_onStarted);
    on<TaskListRefreshRequested>(_onRefreshRequested);
    on<TaskListNextPageRequested>(_onNextPageRequested);
    on<TaskListRetryRequested>(_onRetryRequested);
    on<TaskListTaskUpdated>(_onTaskUpdated);
    on<TaskListSearchQueryChanged>(_onSearchQueryChanged);
    on<TaskListStatusFilterChanged>(_onStatusFilterChanged);
    on<TaskListPriorityFilterChanged>(_onPriorityFilterChanged);
  }

  static const _pageSize = 10;

  final GetTasks _getTasks;
  String? _searchQuery;
  TaskStatus? _statusFilter;
  Priority? _priorityFilter;
  _PendingOperation? _lastFailedOperation;

  Future<void> _onStarted(
    TaskListStarted event,
    Emitter<TaskListState> emit,
  ) async {
    if (state is TaskListLoaded) {
      return;
    }
    emit(const TaskListState.loading());
    await _fetchFirstPage(emit);
  }

  Future<void> _onRefreshRequested(
    TaskListRefreshRequested event,
    Emitter<TaskListState> emit,
  ) async {
    final loaded = state;
    final baseTasks = loaded is TaskListLoaded ? loaded.tasks : const <Task>[];
    final baseHasReachedMax = loaded is TaskListLoaded && loaded.hasReachedMax;

    emit(
      TaskListState.loaded(
        tasks: baseTasks,
        hasReachedMax: baseHasReachedMax,
        isRefreshing: true,
        searchQuery: _searchQuery,
        statusFilter: _statusFilter,
        priorityFilter: _priorityFilter,
      ),
    );

    final result = await _getTasks(
      GetTasksParams(
        page: 1,
        pageSize: _pageSize,
        searchQuery: _searchQuery,
        statusFilter: _statusFilter,
        priorityFilter: _priorityFilter,
      ),
    );

    switch (result) {
      case Success(:final data):
        _lastFailedOperation = null;
        emit(
          TaskListState.loaded(
            tasks: data.items,
            hasReachedMax: data.hasReachedMax,
            searchQuery: _searchQuery,
            statusFilter: _statusFilter,
            priorityFilter: _priorityFilter,
          ),
        );
      case ResultFailure(:final failure):
        _lastFailedOperation = _PendingOperation.refresh;
        emit(
          TaskListState.loaded(
            tasks: baseTasks,
            hasReachedMax: baseHasReachedMax,
            backgroundError: failure.message,
            searchQuery: _searchQuery,
            statusFilter: _statusFilter,
            priorityFilter: _priorityFilter,
          ),
        );
    }
  }

  Future<void> _onNextPageRequested(
    TaskListNextPageRequested event,
    Emitter<TaskListState> emit,
  ) async {
    final loaded = state;
    if (loaded is! TaskListLoaded ||
        loaded.hasReachedMax ||
        loaded.isLoadingMore ||
        loaded.isRefreshing) {
      return;
    }

    emit(loaded.copyWith(isLoadingMore: true, backgroundError: null));

    final nextPage = (loaded.tasks.length ~/ _pageSize) + 1;
    final result = await _getTasks(
      GetTasksParams(
        page: nextPage,
        pageSize: _pageSize,
        searchQuery: _searchQuery,
        statusFilter: _statusFilter,
        priorityFilter: _priorityFilter,
      ),
    );

    final latest = state;
    if (latest is! TaskListLoaded) {
      return;
    }

    switch (result) {
      case Success(:final data):
        _lastFailedOperation = null;
        emit(
          latest.copyWith(
            tasks: [...latest.tasks, ...data.items],
            hasReachedMax: data.hasReachedMax,
            isLoadingMore: false,
          ),
        );
      case ResultFailure(:final failure):
        _lastFailedOperation = _PendingOperation.nextPage;
        emit(
          latest.copyWith(
            isLoadingMore: false,
            backgroundError: failure.message,
          ),
        );
    }
  }

  Future<void> _onRetryRequested(
    TaskListRetryRequested event,
    Emitter<TaskListState> emit,
  ) async {
    final current = state;
    switch (current) {
      case TaskListError():
        emit(const TaskListState.loading());
        await _fetchFirstPage(emit);
      case TaskListLoaded(:final backgroundError):
        if (backgroundError == null) {
          return;
        }
        if (_lastFailedOperation == _PendingOperation.refresh) {
          await _onRefreshRequested(const TaskListRefreshRequested(), emit);
        } else {
          await _onNextPageRequested(const TaskListNextPageRequested(), emit);
        }
      case TaskListInitial():
      case TaskListLoading():
    }
  }

  Future<void> _fetchFirstPage(Emitter<TaskListState> emit) async {
    final result = await _getTasks(
      GetTasksParams(
        page: 1,
        pageSize: _pageSize,
        searchQuery: _searchQuery,
        statusFilter: _statusFilter,
        priorityFilter: _priorityFilter,
      ),
    );
    switch (result) {
      case Success(:final data):
        _lastFailedOperation = null;
        emit(
          TaskListState.loaded(
            tasks: data.items,
            hasReachedMax: data.hasReachedMax,
            searchQuery: _searchQuery,
            statusFilter: _statusFilter,
            priorityFilter: _priorityFilter,
          ),
        );
      case ResultFailure(:final failure):
        emit(TaskListState.error(failure.message));
    }
  }

  void _onTaskUpdated(TaskListTaskUpdated event, Emitter<TaskListState> emit) {
    final current = state;
    if (current is! TaskListLoaded) {
      return;
    }
    emit(
      current.copyWith(
        tasks: [
          for (final task in current.tasks)
            if (task.id == event.task.id) event.task else task,
        ],
      ),
    );
  }

  Future<void> _onSearchQueryChanged(
    TaskListSearchQueryChanged event,
    Emitter<TaskListState> emit,
  ) async {
    _searchQuery = event.query.trim().isEmpty ? null : event.query;
    emit(const TaskListState.loading());
    await _fetchFirstPage(emit);
  }

  Future<void> _onStatusFilterChanged(
    TaskListStatusFilterChanged event,
    Emitter<TaskListState> emit,
  ) async {
    _statusFilter = event.status;
    emit(const TaskListState.loading());
    await _fetchFirstPage(emit);
  }

  Future<void> _onPriorityFilterChanged(
    TaskListPriorityFilterChanged event,
    Emitter<TaskListState> emit,
  ) async {
    _priorityFilter = event.priority;
    emit(const TaskListState.loading());
    await _fetchFirstPage(emit);
  }
}
