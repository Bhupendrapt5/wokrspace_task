import 'package:injectable/injectable.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/core/usecase/usecase.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/repositories/task_repository.dart';

@injectable
class GetTaskById extends UseCase<Task, String> {
  GetTaskById(this._repository);
  final TaskRepository _repository;

  @override
  FutureResult<Task> call(String id) => _repository.getTaskById(id);
}
