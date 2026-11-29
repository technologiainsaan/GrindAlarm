import 'package:alarm/alarm.dart';
import 'package:alarm/model/alarm_settings.dart';
import 'package:alarm/model/notification_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/task_model.dart';

abstract class AlarmService {
  Future<void> init();
  Future<void> requestPermissions();
  Future<void> scheduleTaskAlarm(TaskModel task);
  Future<void> cancelTaskAlarm(String taskId);
  Future<void> stopAlarm(int alarmId);
  Future<void> snoozeAlarm(TaskModel task, {int minutes = 10});
  Stream<AlarmSettings> get ringStream;
  int getAlarmId(String taskId);
}

class NativeAlarmService implements AlarmService {
  static const String _alarmAudioPath = 'assets/alarm.mp3';

  @override
  Stream<AlarmSettings> get ringStream => Alarm.ringStream.stream;

  @override
  int getAlarmId(String taskId) {
    // Generates a positive 31-bit integer ID for AlarmSettings
    return taskId.hashCode.abs() % 2147483647;
  }

  @override
  Future<void> init() async {
    try {
      await Alarm.init();
      debugPrint('[NativeAlarmService] Alarm.init() initialized successfully.');
    } catch (e) {
      debugPrint('[NativeAlarmService] Error during Alarm.init(): $e');
    }
  }

  @override
  Future<void> requestPermissions() async {
    try {
      // 1. Notification Permission (Android 13+)
      final notifStatus = await Permission.notification.status;
      if (!notifStatus.isGranted) {
        final res = await Permission.notification.request();
        debugPrint('[NativeAlarmService] Notification permission status: $res');
      }

      // 2. Exact Alarm Permission (Android 12+)
      final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
      if (!exactAlarmStatus.isGranted) {
        final res = await Permission.scheduleExactAlarm.request();
        debugPrint('[NativeAlarmService] Exact Alarm permission status: $res');
      }
    } catch (e) {
      debugPrint('[NativeAlarmService] Error requesting permissions: $e');
    }
  }

  @override
  Future<void> scheduleTaskAlarm(TaskModel task) async {
    // Only schedule if notifyFriendOnMiss / loud alarm is active and task is not completed
    if (!task.notifyFriendOnMiss || task.isCompleted) {
      await cancelTaskAlarm(task.id);
      return;
    }

    // Do not schedule alarms for deadlines that have already elapsed
    if (task.deadlineTime.isBefore(DateTime.now())) {
      debugPrint(
        '[NativeAlarmService] Skipping alarm schedule for past deadline: ${task.deadlineTime}',
      );
      return;
    }

    final alarmId = getAlarmId(task.id);

    final alarmSettings = AlarmSettings(
      id: alarmId,
      dateTime: task.deadlineTime,
      assetAudioPath: _alarmAudioPath,
      loopAudio: true,
      vibrate: true,
      volume: 1.0, // Max volume (blasts through silent/vibrate)
      fadeDuration: 2.0,
      notificationSettings: NotificationSettings(
        title: '🚨 DEADLINE MISSED: ${task.title}',
        body: 'Mission failed! Stop snoozing and lock in now.',
        stopButton: 'Stop Alarm',
      ),
      warningNotificationOnKill: true,
      androidFullScreenIntent: true, // Opens full-screen alarm interface
    );

    try {
      await Alarm.set(alarmSettings: alarmSettings);
      debugPrint(
        '[NativeAlarmService] Scheduled loud alarm (id: $alarmId) for "${task.title}" at ${task.deadlineTime}',
      );
    } catch (e) {
      debugPrint('[NativeAlarmService] Failed to schedule alarm: $e');
    }
  }

  @override
  Future<void> cancelTaskAlarm(String taskId) async {
    final alarmId = getAlarmId(taskId);
    try {
      final success = await Alarm.stop(alarmId);
      if (success) {
        debugPrint('[NativeAlarmService] Stopped / cancelled alarm for task id: $taskId (alarmId: $alarmId)');
      }
    } catch (e) {
      debugPrint('[NativeAlarmService] Error cancelling alarm: $e');
    }
  }

  @override
  Future<void> stopAlarm(int alarmId) async {
    try {
      await Alarm.stop(alarmId);
      debugPrint('[NativeAlarmService] Stopped active ringing alarm: $alarmId');
    } catch (e) {
      debugPrint('[NativeAlarmService] Error stopping alarm: $e');
    }
  }

  @override
  Future<void> snoozeAlarm(TaskModel task, {int minutes = 10}) async {
    final alarmId = getAlarmId(task.id);
    final snoozeTime = DateTime.now().add(Duration(minutes: minutes));

    final alarmSettings = AlarmSettings(
      id: alarmId,
      dateTime: snoozeTime,
      assetAudioPath: _alarmAudioPath,
      loopAudio: true,
      vibrate: true,
      volume: 1.0,
      fadeDuration: 1.0,
      notificationSettings: NotificationSettings(
        title: '⏰ SNOOZED: ${task.title}',
        body: 'Snoozed for $minutes mins. Get back to work!',
        stopButton: 'Stop Alarm',
      ),
      warningNotificationOnKill: true,
      androidFullScreenIntent: true,
    );

    try {
      await Alarm.set(alarmSettings: alarmSettings);
      debugPrint(
        '[NativeAlarmService] Snoozed alarm for "${task.title}" to $snoozeTime',
      );
    } catch (e) {
      debugPrint('[NativeAlarmService] Failed to snooze alarm: $e');
    }
  }
}
