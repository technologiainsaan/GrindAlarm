import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/priority.dart';
import '../models/task_model.dart';
import '../services/storage_service.dart';
import '../services/alarm_service.dart';
import '../services/accountability_service.dart';
import '../services/telegram_alert_service.dart';
import '../core/utils/date_time_utils.dart';

enum PrioritySort {
  none,
  highToLow,
  lowToHigh,
  deadlineEarliest,
}

class TaskProvider with ChangeNotifier {
  final StorageService _storageService;
  final AlarmService _alarmService;
  final AccountabilityService _accountabilityService;
  final TelegramAlertService _telegramAlertService;
  final _uuid = const Uuid();

  List<TaskModel> _tasks = [];
  List<String> _categories = [];
  String? _selectedCategory; // null = "All"
  Priority? _selectedPriorityFilter; // null = "All"
  PrioritySort _prioritySort = PrioritySort.deadlineEarliest;
  bool _isLoading = true;

  TaskProvider({
    required StorageService storageService,
    required AlarmService alarmService,
    required AccountabilityService accountabilityService,
    required TelegramAlertService telegramAlertService,
  })  : _storageService = storageService,
        _alarmService = alarmService,
        _accountabilityService = accountabilityService,
        _telegramAlertService = telegramAlertService;

  // Getters
  bool get isLoading => _isLoading;
  List<TaskModel> get allTasks => List.unmodifiable(_tasks);
  List<String> get categories => List.unmodifiable(_categories);
  String? get selectedCategory => _selectedCategory;
  Priority? get selectedPriorityFilter => _selectedPriorityFilter;
  PrioritySort get prioritySort => _prioritySort;
  AlarmService get alarmService => _alarmService;
  TelegramAlertService get telegramAlertService => _telegramAlertService;

  // Filtered & Sorted Tasks
  List<TaskModel> get filteredTasks {
    var result = _tasks.where((task) {
      if (_selectedCategory != null &&
          _selectedCategory != 'All' &&
          task.category != _selectedCategory) {
        return false;
      }
      if (_selectedPriorityFilter != null &&
          task.priority != _selectedPriorityFilter) {
        return false;
      }
      return true;
    }).toList();

    result.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }

      switch (_prioritySort) {
        case PrioritySort.highToLow:
          final pA = a.priority.index;
          final pB = b.priority.index;
          if (pA != pB) return pA.compareTo(pB);
          return a.deadlineTime.compareTo(b.deadlineTime);

        case PrioritySort.lowToHigh:
          final pA = a.priority.index;
          final pB = b.priority.index;
          if (pA != pB) return pB.compareTo(pA);
          return a.deadlineTime.compareTo(b.deadlineTime);

        case PrioritySort.deadlineEarliest:
        case PrioritySort.none:
        default:
          return a.deadlineTime.compareTo(b.deadlineTime);
      }
    });

    return result;
  }

  // Today's Progress Statistics
  List<TaskModel> get todayTasks {
    return _tasks.where((task) => DateTimeUtils.isToday(task.deadlineTime)).toList();
  }

  int get todayCompletedCount => todayTasks.where((t) => t.isCompleted).length;
  int get todayTotalCount => todayTasks.length;

  double get todayProgress {
    if (todayTotalCount == 0) return 0.0;
    return todayCompletedCount / todayTotalCount;
  }

  int get overdueCount => _tasks.where((t) => t.isOverdue).length;
  int get totalCompletedCount => _tasks.where((t) => t.isCompleted).length;
  int get totalPendingCount => _tasks.where((t) => !t.isCompleted).length;

  TaskModel? getTaskByAlarmId(int alarmId) {
    try {
      return _tasks.firstWhere(
        (t) => _alarmService.getAlarmId(t.id) == alarmId,
      );
    } catch (_) {
      return null;
    }
  }

  // Initialization
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    await _storageService.init();
    await _alarmService.init();
    _telegramAlertService.init();

    _tasks = _storageService.getTasks();
    _categories = _storageService.getCategories();

    // Re-verify alarms for any incomplete tasks with notifyFriendOnMiss enabled
    for (final task in _tasks) {
      if (task.notifyFriendOnMiss && !task.isCompleted && task.deadlineTime.isAfter(DateTime.now())) {
        await _alarmService.scheduleTaskAlarm(task);
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> requestPermissions() async {
    await _alarmService.requestPermissions();
  }

  // ================= Telegram Trigger Handlers =================

  Future<void> sendTelegramMissedAlert(TaskModel task) async {
    await _telegramAlertService.sendMissedDeadlineAlert(task);
  }

  Future<void> sendTelegramCompletedAlert(TaskModel task) async {
    await _telegramAlertService.sendCompletedAlert(task);
  }

  // ================= Task Actions =================

  Future<void> addTask({
    required String title,
    required String category,
    required Priority priority,
    required DateTime deadlineTime,
    required bool notifyFriendOnMiss,
  }) async {
    final newTask = TaskModel(
      id: _uuid.v4(),
      title: title.trim(),
      category: category,
      priority: priority,
      deadlineTime: deadlineTime,
      isCompleted: false,
      notifyFriendOnMiss: notifyFriendOnMiss,
    );

    _tasks.add(newTask);
    await _storageService.saveTask(newTask);

    if (newTask.notifyFriendOnMiss) {
      await _alarmService.scheduleTaskAlarm(newTask);
    }

    notifyListeners();
  }

  Future<void> updateTask(TaskModel updatedTask) async {
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      await _storageService.saveTask(updatedTask);

      if (updatedTask.notifyFriendOnMiss && !updatedTask.isCompleted) {
        await _alarmService.scheduleTaskAlarm(updatedTask);
      } else {
        await _alarmService.cancelTaskAlarm(updatedTask.id);
      }

      notifyListeners();
    }
  }

  Future<void> toggleTaskCompleted(String taskId) async {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final current = _tasks[index];
      final updated = current.copyWith(isCompleted: !current.isCompleted);
      _tasks[index] = updated;
      await _storageService.toggleTaskCompleted(taskId);

      if (updated.isCompleted) {
        // Cancel alarm immediately
        await _alarmService.cancelTaskAlarm(taskId);

        // Optionally send Telegram completion alert to accountability partner
        if (updated.notifyFriendOnMiss) {
          sendTelegramCompletedAlert(updated);
        }
      } else if (updated.notifyFriendOnMiss) {
        await _alarmService.scheduleTaskAlarm(updated);
      }

      notifyListeners();
    }
  }

  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((t) => t.id == taskId);
    await _storageService.deleteTask(taskId);
    await _alarmService.cancelTaskAlarm(taskId);
    notifyListeners();
  }

  Future<void> stopAlarm(int alarmId) async {
    await _alarmService.stopAlarm(alarmId);
  }

  Future<void> snoozeTaskAlarm(TaskModel task, {int minutes = 10}) async {
    await _alarmService.snoozeAlarm(task, minutes: minutes);
  }

  // Category Actions
  Future<void> addCategory(String category) async {
    final trimmed = category.trim();
    if (trimmed.isEmpty || _categories.contains(trimmed)) return;

    _categories.add(trimmed);
    await _storageService.addCategory(trimmed);
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    if (category == 'All' || category == null) {
      _selectedCategory = null;
    } else {
      _selectedCategory = category;
    }
    notifyListeners();
  }

  void setPriorityFilter(Priority? priority) {
    _selectedPriorityFilter = priority;
    notifyListeners();
  }

  void setPrioritySort(PrioritySort sort) {
    _prioritySort = sort;
    notifyListeners();
  }
}
