import 'package:team_workspace/core/pagination/pagination.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

abstract class TaskRepository {
  FutureResult<PaginatedResult<Task>> getTasks({
    required int page,
    required int pageSize,
  });
}
