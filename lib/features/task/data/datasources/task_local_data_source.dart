import 'package:team_workspace/features/task/data/models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<void> cacheTasks(List<TaskModel> tasks);
  Future<List<TaskModel>> getCachedTasks();
  Future<void> saveTask(TaskModel task);
  Future<void> clearCache();
}
