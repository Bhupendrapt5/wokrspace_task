import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'task_list_state.freezed.dart';

@freezed
sealed class TaskListState with _$TaskListState {
  const factory TaskListState.initial() = TaskListInitial;
  const factory TaskListState.loading() = TaskListLoading;
  const factory TaskListState.loaded({
    required List<Task> tasks,
    required bool hasReachedMax,
    @Default(false) bool isLoadingMore,
    @Default(false) bool isRefreshing,
    String? backgroundError,
    String? searchQuery,
    TaskStatus? statusFilter,
    Priority? priorityFilter,
  }) = TaskListLoaded;
  const factory TaskListState.error(String message) = TaskListError;
}
