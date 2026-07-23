import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'package:team_workspace/core/network/dio_client.dart';
import 'package:team_workspace/core/pagination/paginated_result.dart';
import 'package:team_workspace/core/result/failure.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/data/models/app_user_model.dart';
import 'package:team_workspace/features/task/data/datasources/task_remote_data_source.dart';
import 'package:team_workspace/features/task/data/models/task_model.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task_params.dart';

@Named('api')
@LazySingleton(as: TaskRemoteDataSource)
class DioTaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  DioTaskRemoteDataSourceImpl(this._client);
  final DioClient _client;

  @override
  FutureResult<PaginatedResult<TaskModel>> getTasks({
    required int page,
    required int pageSize,
    String? searchQuery,
    TaskStatus? statusFilter,
    Priority? priorityFilter,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        '_page': page,
        '_limit': pageSize,
        if (searchQuery != null && searchQuery.isNotEmpty) 'q': searchQuery,
        if (statusFilter != null) 'status': statusFilter.name,
        if (priorityFilter != null) 'priority': priorityFilter.name,
      };

      final response = await _client.get<List<dynamic>>(
        '/tasks',
        queryParameters: queryParams,
      );

      final items = (response.data ?? [])
          .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final totalCountStr = response.headers.value('x-total-count');
      final totalCount = totalCountStr != null
          ? int.tryParse(totalCountStr)
          : null;
      final hasReachedMax = totalCount != null
          ? (page * pageSize) >= totalCount
          : items.length < pageSize;

      return Result.success(
        PaginatedResult(items: items, hasReachedMax: hasReachedMax),
      );
    } on DioException catch (e) {
      return Result.failure(_mapDioException(e));
    } on Exception catch (_) {
      return const Result.failure(Failure.server('Unexpected error occurred.'));
    }
  }

  @override
  FutureResult<TaskModel> getTaskById(String id) async {
    try {
      final response = await _client.get<Map<String, dynamic>>('/tasks/$id');
      return Result.success(TaskModel.fromJson(response.data!));
    } on DioException catch (e) {
      return Result.failure(_mapDioException(e));
    } on Exception catch (_) {
      return const Result.failure(Failure.server('Task not found.'));
    }
  }

  @override
  FutureResult<TaskModel> updateTaskStatus({
    required String id,
    required TaskStatus status,
  }) async {
    try {
      final response = await _client.patch<Map<String, dynamic>>(
        '/tasks/$id',
        data: <String, dynamic>{'status': status.name},
      );
      return Result.success(TaskModel.fromJson(response.data!));
    } on DioException catch (e) {
      return Result.failure(_mapDioException(e));
    } on Exception catch (_) {
      return const Result.failure(Failure.server('Failed to update task.'));
    }
  }

  @override
  FutureResult<TaskModel> createTask(CreateTaskParams params) async {
    try {
      final payload = <String, dynamic>{
        'title': params.title,
        'description': params.description,
        'priority': params.priority.name,
        'dueDate': params.dueDate.toIso8601String(),
        'status': 'pending',
        'assignedTo': params.assignedTo != null
            ? AppUserModel.fromEntity(params.assignedTo!).toJson()
            : null,
      };

      final response = await _client.post<Map<String, dynamic>>(
        '/tasks',
        data: payload,
      );

      return Result.success(TaskModel.fromJson(response.data!));
    } on DioException catch (e) {
      return Result.failure(_mapDioException(e));
    } on Exception catch (_) {
      return const Result.failure(Failure.server('Failed to create task.'));
    }
  }

  @override
  FutureResult<TaskModel> updateTask(TaskModel task) async {
    try {
      final response = await _client.patch<Map<String, dynamic>>(
        '/tasks/${task.id}',
        data: task.toJson(),
      );
      return Result.success(TaskModel.fromJson(response.data!));
    } on DioException catch (e) {
      return Result.failure(_mapDioException(e));
    } on Exception catch (_) {
      return const Result.failure(Failure.server('Failed to update task.'));
    }
  }

  Failure _mapDioException(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => const Failure.network(
      'Unable to reach the server. Check your connection.',
    ),
    DioExceptionType.badResponse => Failure.server(
      'Server error (${error.response?.statusCode ?? 500}).',
    ),
    _ => const Failure.server('An unexpected network error occurred.'),
  };
}
