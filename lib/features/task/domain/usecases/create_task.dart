import 'package:injectable/injectable.dart';

import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/core/usecase/usecase.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/repositories/task_repository.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task_params.dart';

@injectable
class CreateTask extends UseCase<Task, CreateTaskParams> {
  CreateTask(this._repository);
  final TaskRepository _repository;

  @override
  FutureResult<Task> call(CreateTaskParams params) =>
      _repository.createTask(params);
}
