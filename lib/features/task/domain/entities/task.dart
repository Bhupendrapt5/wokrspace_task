import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/core/entities/app_user.dart';

part 'task.freezed.dart';

enum Priority { low, medium, high }

enum TaskStatus { pending, inProgress, completed }

@freezed
abstract class Task with _$Task {
  const factory Task({
    required String id,
    required String title,
    required String description,
    required Priority priority,
    required DateTime dueDate,
    @Default(TaskStatus.pending) TaskStatus status,
    AppUser? assignedTo,
  }) = _Task;
}
