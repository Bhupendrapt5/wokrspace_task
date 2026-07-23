import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/core/entities/app_user.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'task_form_event.freezed.dart';

@freezed
sealed class TaskFormEvent with _$TaskFormEvent {
  const factory TaskFormEvent.initialized(Task? initialTask) =
      TaskFormInitialized;
  const factory TaskFormEvent.titleChanged(String title) = TaskFormTitleChanged;
  const factory TaskFormEvent.descriptionChanged(String description) =
      TaskFormDescriptionChanged;
  const factory TaskFormEvent.priorityChanged(Priority priority) =
      TaskFormPriorityChanged;
  const factory TaskFormEvent.dueDateChanged(DateTime dueDate) =
      TaskFormDueDateChanged;
  const factory TaskFormEvent.statusChanged(TaskStatus status) =
      TaskFormStatusChanged;
  const factory TaskFormEvent.assignedToChanged(AppUser? user) =
      TaskFormAssignedToChanged;
  const factory TaskFormEvent.submitted() = TaskFormSubmitted;
}
