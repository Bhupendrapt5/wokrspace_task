import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';

import 'package:team_workspace/features/task/data/datasources/task_local_data_source.dart';
import 'package:team_workspace/features/task/data/models/task_model.dart';

@LazySingleton(as: TaskLocalDataSource)
class HiveTaskLocalDataSourceImpl implements TaskLocalDataSource {
  static const String _boxName = 'tasks_box';
  static const String _tasksKey = 'cached_tasks';

  Box<String>? _box;

  Future<Box<String>> get _openBox async {
    _box ??= await Hive.openBox<String>(_boxName);
    return _box!;
  }

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    final box = await _openBox;
    final jsonList = tasks.map((e) => jsonEncode(e.toJson())).toList();
    await box.put(_tasksKey, jsonEncode(jsonList));
  }

  @override
  Future<List<TaskModel>> getCachedTasks() async {
    final box = await _openBox;
    final raw = box.get(_tasksKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final jsonList = (jsonDecode(raw) as List<dynamic>).cast<String>();
    return jsonList
        .map((e) => TaskModel.fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveTask(TaskModel task) async {
    final current = await getCachedTasks();
    final index = current.indexWhere((e) => e.id == task.id);
    if (index != -1) {
      current[index] = task;
    } else {
      current.insert(0, task);
    }
    await cacheTasks(current);
  }

  @override
  Future<void> clearCache() async {
    final box = await _openBox;
    await box.delete(_tasksKey);
  }
}
