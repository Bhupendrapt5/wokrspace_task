import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/features/auth/data/models/app_user_model.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'task_model.freezed.dart';
part 'task_model.g.dart';

@freezed
abstract class TaskModel with _$TaskModel {
  const factory TaskModel({
    required String id,
    required String title,
    required String description,
    required String priority,
    required String dueDate,
    required String status,
    AppUserModel? assignedTo,
  }) = _TaskModel;

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(json);

  const TaskModel._();

  Task toEntity() => Task(
    id: id,
    title: title,
    description: description,
    priority: _priorityFromJson(priority),
    dueDate: DateTime.parse(dueDate),
    status: _statusFromJson(status),
    assignedTo: assignedTo?.toEntity(),
  );

  TaskModel withStatus(TaskStatus status) =>
      copyWith(status: _statusToJson(status));
}

Priority _priorityFromJson(String value) => switch (value) {
  'low' => Priority.low,
  'medium' => Priority.medium,
  'high' => Priority.high,
  _ => throw FormatException('Unknown priority: $value'),
};

TaskStatus _statusFromJson(String value) => switch (value) {
  'pending' => TaskStatus.pending,
  'in_progress' => TaskStatus.inProgress,
  'completed' => TaskStatus.completed,
  _ => throw FormatException('Unknown status: $value'),
};

String _statusToJson(TaskStatus value) => switch (value) {
  TaskStatus.pending => 'pending',
  TaskStatus.inProgress => 'in_progress',
  TaskStatus.completed => 'completed',
};
