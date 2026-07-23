import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'task_detail_state.freezed.dart';

@freezed
sealed class TaskDetailState with _$TaskDetailState {
  const factory TaskDetailState.initial() = TaskDetailInitial;
  const factory TaskDetailState.loading() = TaskDetailLoading;
  const factory TaskDetailState.loaded({
    required Task task,
    @Default(false) bool isUpdating,
    String? updateError,
  }) = TaskDetailLoaded;
  const factory TaskDetailState.error(String message) = TaskDetailError;
}
