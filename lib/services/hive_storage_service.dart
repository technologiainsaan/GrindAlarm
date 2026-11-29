import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../core/constants/app_strings.dart';
import '../models/priority.dart';
import '../models/task_model.dart';
import 'storage_service.dart';

class HiveStorageService implements StorageService {
  static const String _tasksBoxName = 'grind_tasks_box';
  static const String _settingsBoxName = 'grind_settings_box';
  static const String _categoriesKey = 'user_categories';

  late Box<TaskModel> _tasksBox;
  late Box _settingsBox;

  @override
  Future<void> init() async {
    await Hive.initFlutter();

    // Register Hive Adapters if not already registered
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PriorityAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TaskModelAdapter());
    }

    _tasksBox = await Hive.openBox<TaskModel>(_tasksBoxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);

    // Seed default categories if empty
    final existingCategories = _settingsBox.get(_categoriesKey);
    if (existingCategories == null || (existingCategories as List).isEmpty) {
      await _settingsBox.put(
        _categoriesKey,
        List<String>.from(AppStrings.defaultCategories),
      );
    }

    // Seed initial welcome tasks if this is a brand new install
    if (_tasksBox.isEmpty) {
      await _seedInitialTasks();
    }
  }

  Future<void> _seedInitialTasks() async {
    final now = DateTime.now();
    final sampleTasks = [
      TaskModel(
        id: 'seed-1',
        title: 'Morning 5km Run & Core Calisthenics',
        category: AppStrings.categoryWorkout,
        priority: Priority.high,
        deadlineTime: DateTime(now.year, now.month, now.day, 10, 0),
        isCompleted: true,
        notifyFriendOnMiss: true,
      ),
      TaskModel(
        id: 'seed-2',
        title: 'Revise Operating Systems & Memory Management',
        category: AppStrings.categorySyllabus,
        priority: Priority.high,
        deadlineTime: DateTime(now.year, now.month, now.day, 18, 0),
        isCompleted: false,
        notifyFriendOnMiss: true,
      ),
      TaskModel(
        id: 'seed-3',
        title: 'Complete Distributed Systems Project Milestone 1',
        category: AppStrings.categoryAssignment,
        priority: Priority.medium,
        deadlineTime: DateTime(now.year, now.month, now.day, 22, 30),
        isCompleted: false,
        notifyFriendOnMiss: false,
      ),
      TaskModel(
        id: 'seed-4',
        title: 'Solve 3 LeetCode Graph Problems (Hard)',
        category: AppStrings.categoryGrindWork,
        priority: Priority.low,
        deadlineTime: DateTime(now.year, now.month, now.day, 23, 59),
        isCompleted: false,
        notifyFriendOnMiss: true,
      ),
    ];

    for (final task in sampleTasks) {
      await _tasksBox.put(task.id, task);
    }
  }

  @override
  List<TaskModel> getTasks() {
    return _tasksBox.values.toList();
  }

  @override
  Future<void> saveTask(TaskModel task) async {
    await _tasksBox.put(task.id, task);
  }

  @override
  Future<void> deleteTask(String id) async {
    await _tasksBox.delete(id);
  }

  @override
  Future<void> toggleTaskCompleted(String id) async {
    final task = _tasksBox.get(id);
    if (task != null) {
      final updated = task.copyWith(isCompleted: !task.isCompleted);
      await _tasksBox.put(id, updated);
    }
  }

  @override
  List<String> getCategories() {
    final categories = _settingsBox.get(_categoriesKey);
    if (categories != null && categories is List) {
      return List<String>.from(categories);
    }
    return List<String>.from(AppStrings.defaultCategories);
  }

  @override
  Future<void> addCategory(String category) async {
    final trimmed = category.trim();
    if (trimmed.isEmpty) return;

    final categories = getCategories();
    if (!categories.contains(trimmed)) {
      categories.add(trimmed);
      await _settingsBox.put(_categoriesKey, categories);
    }
  }

  @override
  Future<void> deleteCategory(String category) async {
    final categories = getCategories();
    // Keep at least default categories or allow delete if custom
    categories.remove(category);
    await _settingsBox.put(_categoriesKey, categories);
  }
}
