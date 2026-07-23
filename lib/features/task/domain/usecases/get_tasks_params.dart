import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

part 'get_tasks_params.freezed.dart';

@freezed
abstract class GetTasksParams with _$GetTasksParams {
  const factory GetTasksParams({
    required int page,
    required int pageSize,
    String? searchQuery,
    TaskStatus? statusFilter,
    Priority? priorityFilter,
  }) = _GetTasksParams;
}
