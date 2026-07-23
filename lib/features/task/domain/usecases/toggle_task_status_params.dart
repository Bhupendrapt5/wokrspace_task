import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'toggle_task_status_params.freezed.dart';

@freezed
abstract class ToggleTaskStatusParams with _$ToggleTaskStatusParams {
  const factory ToggleTaskStatusParams({
    required String taskID,
    required TaskStatus newStatus,
  }) = _ToggleTaskStatusParams;
}
