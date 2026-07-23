import 'package:injectable/injectable.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/repositories/task_repository.dart';

@lazySingleton
class UpdateTask {
  const UpdateTask(this._repository);
  final TaskRepository _repository;

  FutureResult<Task> call(Task task) => _repository.updateTask(task);
}
