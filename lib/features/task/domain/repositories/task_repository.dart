import 'package:team_workspace/core/pagination/paginated_result.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task_params.dart';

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
  FutureResult<Task> createTask(CreateTaskParams params);
  FutureResult<Task> updateTask(Task task);
}
