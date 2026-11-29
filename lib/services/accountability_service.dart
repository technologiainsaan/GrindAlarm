import 'package:flutter/foundation.dart';
import '../models/task_model.dart';

abstract class AccountabilityService {
  Future<void> sendMissedDeadlineAlert({
    required TaskModel task,
    required String friendContactOrChatId,
  });

  Future<void> sendDailyAccountabilityReport({
    required List<TaskModel> completedTasks,
    required List<TaskModel> missedTasks,
  });
}

class TelegramAccountabilityService implements AccountabilityService {
  @override
  Future<void> sendMissedDeadlineAlert({
    required TaskModel task,
    required String friendContactOrChatId,
  }) async {
    // Modular hook: Ready to dispatch Telegram Bot API alert or SMS webhook
    // e.g. "🚨 GRIND ALERT: Your friend failed their deadline: [Task Title]! Call them out now!"
    debugPrint(
      '[AccountabilityService] Telegram Bot Dispatch to $friendContactOrChatId: '
      'GRIND ALERT: "${task.title}" missed! Deadline was ${task.deadlineTime}',
    );
  }

  @override
  Future<void> sendDailyAccountabilityReport({
    required List<TaskModel> completedTasks,
    required List<TaskModel> missedTasks,
  }) async {
    debugPrint(
      '[AccountabilityService] Daily report: Completed: ${completedTasks.length}, Missed: ${missedTasks.length}',
    );
  }
}
