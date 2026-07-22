import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_list_event.freezed.dart';

@freezed
sealed class TaskListEvent with _$TaskListEvent {
  const factory TaskListEvent.started() = TaskListStarted;
  const factory TaskListEvent.refreshRequested() = TaskListRefreshRequested;
  const factory TaskListEvent.nextPageRequested() = TaskListNextPageRequested;
  const factory TaskListEvent.retryRequested() = TaskListRetryRequested;
}
