import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/utils/date_time_utils.dart';
import '../models/task_model.dart';
import 'telegram_config_service.dart';

class TelegramAlertResult {
  final bool success;
  final String message;

  TelegramAlertResult({required this.success, required this.message});
}

class TelegramAlertService {
  static const String _pendingQueueKey = 'tg_pending_alerts_queue';
  StreamSubscription? _connectivitySubscription;

  void init() {
    // Listen to network changes and auto-retry pending alerts when reconnected
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((results) {
      final hasConnection = results.any((r) => r != ConnectivityResult.none);
      if (hasConnection) {
        debugPrint('[TelegramAlertService] Internet reconnected. Flushing offline queue...');
        flushPendingQueue();
      }
    });

    // Initial flush attempt on startup
    flushPendingQueue();
  }

  void dispose() {
    _connectivitySubscription?.cancel();
  }

  Future<TelegramAlertResult> sendTestAlert({
    required String botToken,
    required String chatId,
    required String friendName,
  }) async {
    final name = friendName.trim().isNotEmpty ? friendName.trim() : 'Accountability Partner';
    final text = '''
⚡ <b>GrindAlarm Accountability Connected!</b>

Hello <b>$name</b>! You have been set as the accountability partner for GrindAlarm.
Whenever a mission deadline is breached, you will receive an immediate emergency alert here.
''';

    return await _postTelegramMessage(
      botToken: botToken,
      chatId: chatId,
      text: text,
      enqueueOnFail: false,
    );
  }

  Future<void> sendMissedDeadlineAlert(TaskModel task) async {
    final config = await TelegramConfigService.getConfig();
    if (!config.isConfigured) {
      debugPrint('[TelegramAlertService] Skipping missed alert: Telegram not configured.');
      return;
    }

    final friend = config.friendName.isNotEmpty ? config.friendName : 'Friend';
    final timeStr = DateTimeUtils.formatDeadline(task.deadlineTime);

    final text = '''
🚨 <b>MISSED DEADLINE ALERT!</b>

Hey <b>$friend</b>, your friend has failed their grind deadline:

📌 <b>Mission:</b> ${task.title}
📂 <b>Category:</b> ${task.category}
⚡ <b>Priority:</b> ${task.priority.displayName.toUpperCase()}
⏰ <b>Deadline:</b> $timeStr

<i>Call or message them right now to get them off their phone and back to work!</i>
''';

    await _postTelegramMessage(
      botToken: config.botToken,
      chatId: config.chatId,
      text: text,
      enqueueOnFail: true,
    );
  }

  Future<void> sendCompletedAlert(TaskModel task) async {
    final config = await TelegramConfigService.getConfig();
    if (!config.isConfigured || !config.notifyOnDone) {
      return;
    }

    final friend = config.friendName.isNotEmpty ? config.friendName : 'Friend';
    final nowStr = DateTimeUtils.formatTime(DateTime.now());

    final text = '''
✅ <b>MISSION CRUSHED!</b>

Hey <b>$friend</b>, good news! Your friend just locked in and completed their mission:

📌 <b>Mission:</b> ${task.title}
📂 <b>Category:</b> ${task.category}
⏰ <b>Completed at:</b> $nowStr

<i>They beat the excuses today. Accountability works!</i>
''';

    await _postTelegramMessage(
      botToken: config.botToken,
      chatId: config.chatId,
      text: text,
      enqueueOnFail: true,
    );
  }

  Future<TelegramAlertResult> _postTelegramMessage({
    required String botToken,
    required String chatId,
    required String text,
    required bool enqueueOnFail,
  }) async {
    final cleanToken = botToken.trim();
    final cleanChatId = chatId.trim();

    if (cleanToken.isEmpty || cleanChatId.isEmpty) {
      return TelegramAlertResult(
        success: false,
        message: 'Bot token and Chat ID are required.',
      );
    }

    final uri = Uri.parse('https://api.telegram.org/bot$cleanToken/sendMessage');

    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'chat_id': cleanChatId,
              'text': text,
              'parse_mode': 'HTML',
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        debugPrint('[TelegramAlertService] Telegram alert dispatched successfully to $cleanChatId.');
        return TelegramAlertResult(
          success: true,
          message: 'Alert sent successfully to Telegram!',
        );
      } else {
        final body = jsonDecode(response.body);
        final description = body['description'] ?? 'HTTP ${response.statusCode}';
        debugPrint('[TelegramAlertService] Telegram API Error: $description');

        if (enqueueOnFail) {
          await _enqueueOfflineMessage(text);
        }

        return TelegramAlertResult(
          success: false,
          message: 'Telegram Error: $description',
        );
      }
    } on SocketException catch (_) {
      debugPrint('[TelegramAlertService] Network offline. Storing in pending queue.');
      if (enqueueOnFail) {
        await _enqueueOfflineMessage(text);
      }
      return TelegramAlertResult(
        success: false,
        message: 'No internet connection. Alert stored in offline queue.',
      );
    } catch (e) {
      debugPrint('[TelegramAlertService] Error sending Telegram alert: $e');
      if (enqueueOnFail) {
        await _enqueueOfflineMessage(text);
      }
      return TelegramAlertResult(
        success: false,
        message: 'Failed to send alert: $e',
      );
    }
  }

  // ================= Offline Queue Handling =================

  Future<void> _enqueueOfflineMessage(String text) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_pendingQueueKey) ?? [];
      list.add(text);
      await prefs.setStringList(_pendingQueueKey, list);
      debugPrint('[TelegramAlertService] Enqueued alert. Total pending in queue: ${list.length}');
    } catch (e) {
      debugPrint('[TelegramAlertService] Failed to enqueue alert: $e');
    }
  }

  Future<void> flushPendingQueue() async {
    try {
      final config = await TelegramConfigService.getConfig();
      if (!config.isConfigured) return;

      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_pendingQueueKey) ?? [];
      if (list.isEmpty) return;

      debugPrint('[TelegramAlertService] Flushing ${list.length} pending offline alerts...');
      final remaining = <String>[];

      for (final text in list) {
        final uri = Uri.parse(
          'https://api.telegram.org/bot${config.botToken}/sendMessage',
        );

        try {
          final res = await http
              .post(
                uri,
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({
                  'chat_id': config.chatId,
                  'text': text,
                  'parse_mode': 'HTML',
                }),
              )
              .timeout(const Duration(seconds: 10));

          if (res.statusCode != 200) {
            remaining.add(text);
          }
        } catch (_) {
          // Still offline or network fail, keep for next retry
          remaining.add(text);
          break;
        }
      }

      await prefs.setStringList(_pendingQueueKey, remaining);
      debugPrint('[TelegramAlertService] Queue flush complete. Remaining: ${remaining.length}');
    } catch (e) {
      debugPrint('[TelegramAlertService] Error flushing pending queue: $e');
    }
  }
}
