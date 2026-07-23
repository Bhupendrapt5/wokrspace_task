import 'package:team_workspace/core/pagination/paginated_result.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';

abstract class TaskRepository {
  FutureResult<PaginatedResult<Task>> getTasks({
    required int page,
    required int pageSize,
    String? searchQuery,
    TaskStatus? statusFilter,
    Priority? priorityFilter,
  });

  FutureResult<Task> getTaskById(String id);
  FutureResult<Task> updateTaskStatus({
    required String id,
    required TaskStatus status,
  });
}
