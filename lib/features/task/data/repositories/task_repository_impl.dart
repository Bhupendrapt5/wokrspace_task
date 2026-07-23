import 'package:injectable/injectable.dart';

import 'package:team_workspace/core/pagination/paginated_result.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/data/models/app_user_model.dart';
import 'package:team_workspace/features/task/data/datasources/task_local_data_source.dart';
import 'package:team_workspace/features/task/data/datasources/task_remote_data_source.dart';
import 'package:team_workspace/features/task/data/models/task_model.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/repositories/task_repository.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task_params.dart';

@LazySingleton(as: TaskRepository)
class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._remoteDataSource, this._localDataSource);
  final TaskRemoteDataSource _remoteDataSource;
  final TaskLocalDataSource _localDataSource;

  @override
  FutureResult<PaginatedResult<Task>> getTasks({
    required int page,
    required int pageSize,
    String? searchQuery,
    TaskStatus? statusFilter,
    Priority? priorityFilter,
  }) async {
    final result = await _remoteDataSource.getTasks(
      page: page,
      pageSize: pageSize,
      searchQuery: searchQuery,
      statusFilter: statusFilter,
      priorityFilter: priorityFilter,
    );
    return result.when(
      success: (data) async {
        if (page == 1) {
          await _localDataSource.cacheTasks(data.items);
        }
        return Result.success(
          PaginatedResult(
            items: data.items.map((model) => model.toEntity()).toList(),
            hasReachedMax: data.hasReachedMax,
          ),
        );
      },
      failure: (failure) async {
        if (page == 1) {
          final cached = await _localDataSource.getCachedTasks();
          if (cached.isNotEmpty) {
            return Result.success(
              PaginatedResult(
                items: cached.map((model) => model.toEntity()).toList(),
                hasReachedMax: true,
              ),
            );
          }
        }
        return Result.failure(failure);
      },
    );
  }

  @override
  FutureResult<Task> getTaskById(String id) async {
    final result = await _remoteDataSource.getTaskById(id);
    return result.when(
      success: (data) => Result.success(data.toEntity()),
      failure: Result.failure,
    );
  }

  @override
  FutureResult<Task> updateTaskStatus({
    required String id,
    required TaskStatus status,
  }) async {
    final result = await _remoteDataSource.updateTaskStatus(
      id: id,
      status: status,
    );
    return result.when(
      success: (data) async {
        await _localDataSource.saveTask(data);
        return Result.success(data.toEntity());
      },
      failure: Result.failure,
    );
  }

  @override
  FutureResult<Task> createTask(CreateTaskParams params) async {
    final result = await _remoteDataSource.createTask(params);
    return result.when(
      success: (data) async {
        await _localDataSource.saveTask(data);
        return Result.success(data.toEntity());
      },
      failure: Result.failure,
    );
  }

  @override
  FutureResult<Task> updateTask(Task task) async {
    final model = TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      priority: task.priority.name,
      dueDate: task.dueDate.toIso8601String(),
      status: task.status.name,
      assignedTo: task.assignedTo != null
          ? AppUserModel.fromEntity(task.assignedTo!)
          : null,
    );
    final result = await _remoteDataSource.updateTask(model);
    return result.when(
      success: (data) async {
        await _localDataSource.saveTask(data);
        return Result.success(data.toEntity());
      },
      failure: Result.failure,
    );
  }
}
