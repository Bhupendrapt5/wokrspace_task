import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:injectable/injectable.dart';

import 'package:team_workspace/core/pagination/paginated_result.dart';
import 'package:team_workspace/core/result/failure.dart';
import 'package:team_workspace/core/result/result.dart';
import 'package:team_workspace/features/auth/data/models/app_user_model.dart';
import 'package:team_workspace/features/task/data/datasources/task_remote_data_source.dart';
import 'package:team_workspace/features/task/data/models/task_model.dart';
import 'package:team_workspace/features/task/domain/entities/task.dart';
import 'package:team_workspace/features/task/domain/usecases/create_task_params.dart';

@LazySingleton(as: TaskRemoteDataSource)
class LocalJsonTaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  LocalJsonTaskRemoteDataSourceImpl() : _random = Random();

  static const _assetPath = 'assets/mock/tasks.json';
  static const _simulatedDelay = Duration(milliseconds: 600);
  static const _simulatedErrorRate = 0.15;

  final Random _random;
  List<TaskModel>? _cachedTasks;

  @override
  FutureResult<PaginatedResult<TaskModel>> getTasks({
    required int page,
    required int pageSize,
    String? searchQuery,
    TaskStatus? statusFilter,
    Priority? priorityFilter,
  }) async {
    try {
      await Future<void>.delayed(_simulatedDelay);

      if (_random.nextDouble() < _simulatedErrorRate) {
        return const Result.failure(
          Failure.network('Unable to reach the server. Please try again.'),
        );
      }

      var tasks = await _loadTasks();

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final query = searchQuery.trim().toLowerCase();
        tasks = tasks.where((task) {
          final titleMatch = task.title.toLowerCase().contains(query);
          final descMatch = task.description.toLowerCase().contains(query);
          return titleMatch || descMatch;
        }).toList();
      }

      if (statusFilter != null) {
        tasks = tasks
            .where((task) => task.toEntity().status == statusFilter)
            .toList();
      }

      if (priorityFilter != null) {
        tasks = tasks
            .where((task) => task.toEntity().priority == priorityFilter)
            .toList();
      }

      final start = (page - 1) * pageSize;
      if (start >= tasks.length) {
        return const Result.success(
          PaginatedResult(items: [], hasReachedMax: true),
        );
      }

      final end = min(start + pageSize, tasks.length);
      return Result.success(
        PaginatedResult(
          items: tasks.sublist(start, end),
          hasReachedMax: end >= tasks.length,
        ),
      );
    } on FormatException {
      return const Result.failure(Failure.server('Malformed task data.'));
    }
  }

  @override
  FutureResult<TaskModel> getTaskById(String id) async {
    try {
      await Future<void>.delayed(_simulatedDelay);

      if (_random.nextDouble() < _simulatedErrorRate) {
        return const Result.failure(
          Failure.network('Unable to reach the server. Please try again.'),
        );
      }

      final tasks = await _loadTasks();
      final index = tasks.indexWhere((task) => task.id == id);
      if (index == -1) {
        return const Result.failure(Failure.server('Task not found.'));
      }

      return Result.success(tasks[index]);
    } on FormatException {
      return const Result.failure(Failure.server('Malformed task data.'));
    }
  }

  @override
  FutureResult<TaskModel> updateTaskStatus({
    required String id,
    required TaskStatus status,
  }) async {
    try {
      await Future<void>.delayed(_simulatedDelay);

      if (_random.nextDouble() < _simulatedErrorRate) {
        return const Result.failure(
          Failure.network('Unable to reach the server. Please try again.'),
        );
      }

      final tasks = await _loadTasks();
      final index = tasks.indexWhere((task) => task.id == id);
      if (index == -1) {
        return const Result.failure(Failure.server('Task not found.'));
      }

      final updated = tasks[index].withStatus(status);
      tasks[index] = updated;
      return Result.success(updated);
    } on FormatException {
      return const Result.failure(Failure.server('Malformed task data.'));
    }
  }

  @override
  FutureResult<TaskModel> createTask(CreateTaskParams params) async {
    try {
      await Future<void>.delayed(_simulatedDelay);

      if (_random.nextDouble() < _simulatedErrorRate) {
        return const Result.failure(
          Failure.network('Unable to reach the server. Please try again.'),
        );
      }

      final tasks = await _loadTasks();
      final newId = (tasks.length + 1).toString();
      final newModel = TaskModel(
        id: newId,
        title: params.title,
        description: params.description,
        priority: params.priority.name,
        dueDate: params.dueDate.toIso8601String(),
        status: 'pending',
        assignedTo: params.assignedTo != null
            ? AppUserModel.fromEntity(params.assignedTo!)
            : null,
      );

      tasks.insert(0, newModel);
      return Result.success(newModel);
    } on FormatException {
      return const Result.failure(Failure.server('Malformed task data.'));
    }
  }

  @override
  FutureResult<TaskModel> updateTask(TaskModel task) async {
    try {
      await Future<void>.delayed(_simulatedDelay);

      if (_random.nextDouble() < _simulatedErrorRate) {
        return const Result.failure(
          Failure.network('Unable to reach the server. Please try again.'),
        );
      }

      final tasks = await _loadTasks();
      final index = tasks.indexWhere((t) => t.id == task.id);
      if (index == -1) {
        return const Result.failure(Failure.server('Task not found.'));
      }

      tasks[index] = task;
      return Result.success(task);
    } on FormatException {
      return const Result.failure(Failure.server('Malformed task data.'));
    }
  }

  Future<List<TaskModel>> _loadTasks() async {
    final cached = _cachedTasks;
    if (cached != null) {
      return cached;
    }

    final raw = await rootBundle.loadString(_assetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    final tasks = decoded
        .map((e) => TaskModel.fromJson(e as Map<String, dynamic>))
        .toList();
    _cachedTasks = tasks;
    return tasks;
  }
}
