import 'package:team_workspace/core/pagination/paginated_result.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/data/models/task_model.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task_params.dart';

abstract class TaskRemoteDataSource {
  FutureResult<PaginatedResult<TaskModel>> getTasks({
    required int page,
    required int pageSize,
    String? searchQuery,
    TaskStatus? statusFilter,
    Priority? priorityFilter,
  });

  FutureResult<TaskModel> getTaskById(String id);

  FutureResult<TaskModel> updateTaskStatus({
    required String id,
    required TaskStatus status,
  });

  FutureResult<TaskModel> createTask(CreateTaskParams params);

  FutureResult<TaskModel> updateTask(TaskModel task);
}
