import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/core/entities/app_user.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'task_form_state.freezed.dart';

@freezed
sealed class TaskFormState with _$TaskFormState {
  const factory TaskFormState.initial({
    @Default('') String title,
    @Default('') String description,
    @Default(Priority.medium) Priority priority,
    DateTime? dueDate,
    AppUser? assignedTo,
    @Default(false) bool isSubmitting,
    String? errorMessage,
    Task? createdTask,
  }) = _TaskFormState;
}
