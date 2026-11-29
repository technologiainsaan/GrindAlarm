import '../models/task_model.dart';

abstract class StorageService {
  Future<void> init();
  List<TaskModel> getTasks();
  Future<void> saveTask(TaskModel task);
  Future<void> deleteTask(String id);
  Future<void> toggleTaskCompleted(String id);
  List<String> getCategories();
  Future<void> addCategory(String category);
  Future<void> deleteCategory(String category);
}
