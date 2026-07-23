import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'task_detail_event.freezed.dart';

@freezed
sealed class TaskDetailEvent with _$TaskDetailEvent {
  const factory TaskDetailEvent.started(String taskId) = TaskDetailStarted;
  const factory TaskDetailEvent.markCompletedRequested() =
      TaskDetailMarkCompletedRequested;
  const factory TaskDetailEvent.reopenRequested(TaskStatus targetStatus) =
      TaskDetailReopenRequested;
  const factory TaskDetailEvent.taskUpdated(Task task) = TaskDetailTaskUpdated;
  const factory TaskDetailEvent.retryRequested() = TaskDetailRetryRequested;
}
