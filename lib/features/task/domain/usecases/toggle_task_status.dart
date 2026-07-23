import 'package:injectable/injectable.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/core/usecase/usecase.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/repositories/task_repository.dart';
import 'package:team_workspace/features/task/domain/usecases/toggle_task_status_params.dart';

@injectable
class ToggleTaskStatus extends UseCase<Task, ToggleTaskStatusParams> {
  ToggleTaskStatus(this._repository);
  final TaskRepository _repository;

  @override
  FutureResult<Task> call(ToggleTaskStatusParams params) =>
      _repository.updateTaskStatus(id: params.taskID, status: params.newStatus);
}
