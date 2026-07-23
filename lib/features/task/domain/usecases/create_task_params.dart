import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/core/entities/app_user.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'create_task_params.freezed.dart';

@freezed
abstract class CreateTaskParams with _$CreateTaskParams {
  const factory CreateTaskParams({
    required String title,
    required String description,
    required DateTime dueDate, 
    @Default(Priority.medium) Priority priority,
    AppUser? assignedTo,
  }) = _CreateTaskParams;
}
