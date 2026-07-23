import 'package:injectable/injectable.dart';
import 'package:team_workspace/core/pagination/paginated_result.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/core/usecase/usecase.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/repositories/task_repository.dart';
import 'package:team_workspace/features/task/domain/usecases/get_tasks_params.dart';

@injectable
class GetTasks extends UseCase<PaginatedResult<Task>, GetTasksParams> {
  GetTasks(this._repository);
  final TaskRepository _repository;

  @override
  FutureResult<PaginatedResult<Task>> call(GetTasksParams params) =>
      _repository.getTasks(
        page: params.page,
        pageSize: params.pageSize,
        searchQuery: params.searchQuery,
        statusFilter: params.statusFilter,
        priorityFilter: params.priorityFilter,
      );
}
