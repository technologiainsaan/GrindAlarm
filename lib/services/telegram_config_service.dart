import 'package:shared_preferences/shared_preferences.dart';

class TelegramConfig {
  final String friendName;
  final String botToken;
  final String chatId;
  final bool notifyOnDone;

  const TelegramConfig({
    required this.friendName,
    required this.botToken,
    required this.chatId,
    this.notifyOnDone = false,
  });

  bool get isConfigured =>
      botToken.trim().isNotEmpty && chatId.trim().isNotEmpty;
}

class TelegramConfigService {
  static const String _friendNameKey = 'tg_friend_name';
  static const String _botTokenKey = 'tg_bot_token';
  static const String _chatIdKey = 'tg_chat_id';
  static const String _notifyOnDoneKey = 'tg_notify_on_done';

  static Future<TelegramConfig> getConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return TelegramConfig(
      friendName: prefs.getString(_friendNameKey) ?? '',
      botToken: prefs.getString(_botTokenKey) ?? '',
      chatId: prefs.getString(_chatIdKey) ?? '',
      notifyOnDone: prefs.getBool(_notifyOnDoneKey) ?? false,
    );
  }

  static Future<void> saveConfig({
    required String friendName,
    required String botToken,
    required String chatId,
    bool? notifyOnDone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_friendNameKey, friendName.trim());
    await prefs.setString(_botTokenKey, botToken.trim());
    await prefs.setString(_chatIdKey, chatId.trim());
    if (notifyOnDone != null) {
      await prefs.setBool(_notifyOnDoneKey, notifyOnDone);
    }
  }

  static Future<void> setNotifyOnDone(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifyOnDoneKey, value);
  }

  static Future<bool> isConfigured() async {
    final config = await getConfig();
    return config.isConfigured;
  }
}
