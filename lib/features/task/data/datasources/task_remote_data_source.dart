import 'package:team_workspace/core/pagination/paginated_result.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/data/models/task_model.dart';

abstract class TaskRemoteDataSource {
  FutureResult<PaginatedResult<TaskModel>> getTasks({
    required int page,
    required int pageSize,
  });
}
