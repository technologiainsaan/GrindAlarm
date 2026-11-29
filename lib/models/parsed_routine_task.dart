import 'priority.dart';
import 'task_model.dart';

class ParsedRoutineTask {
  final String id;
  String title;
  String category;
  Priority priority;
  DateTime deadlineTime;
  bool isSelected;

  ParsedRoutineTask({
    required this.id,
    required this.title,
    required this.category,
    required this.priority,
    required this.deadlineTime,
    this.isSelected = true,
  });

  TaskModel toTaskModel({bool notifyFriendOnMiss = true}) {
    return TaskModel(
      id: id,
      title: title,
      category: category,
      priority: priority,
      deadlineTime: deadlineTime,
      isCompleted: false,
      notifyFriendOnMiss: notifyFriendOnMiss,
    );
  }
}
