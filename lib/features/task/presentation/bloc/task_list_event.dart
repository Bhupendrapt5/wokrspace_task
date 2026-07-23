import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'task_list_event.freezed.dart';

@freezed
sealed class TaskListEvent with _$TaskListEvent {
  const factory TaskListEvent.started() = TaskListStarted;
  const factory TaskListEvent.refreshRequested() = TaskListRefreshRequested;
  const factory TaskListEvent.nextPageRequested() = TaskListNextPageRequested;
  const factory TaskListEvent.retryRequested() = TaskListRetryRequested;
  const factory TaskListEvent.taskUpdated(Task task) = TaskListTaskUpdated;
  const factory TaskListEvent.searchQueryChanged(String query) =
      TaskListSearchQueryChanged;
  const factory TaskListEvent.statusFilterChanged(TaskStatus? status) =
      TaskListStatusFilterChanged;
  const factory TaskListEvent.priorityFilterChanged(Priority? priority) =
      TaskListPriorityFilterChanged;
}
