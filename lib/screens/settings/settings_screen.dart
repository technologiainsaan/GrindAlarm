import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../services/api_key_service.dart';
import '../../services/telegram_alert_service.dart';
import '../../services/telegram_config_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Gemini State
  final _geminiKeyController = TextEditingController();
  bool _obscureGeminiKey = true;
  bool _isGeminiConfigured = false;
  bool _isSavingGemini = false;

  // Telegram State
  final _friendNameController = TextEditingController();
  final _botTokenController = TextEditingController();
  final _chatIdController = TextEditingController();
  bool _notifyOnDone = false;
  bool _obscureBotToken = true;
  bool _isTelegramConfigured = false;
  bool _isSavingTelegram = false;
  bool _isSendingTestAlert = false;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllSettings();
  }

  Future<void> _loadAllSettings() async {
    final geminiKey = await ApiKeyService.getGeminiApiKey();
    final tgConfig = await TelegramConfigService.getConfig();

    if (mounted) {
      setState(() {
        if (geminiKey != null && geminiKey.isNotEmpty) {
          _geminiKeyController.text = geminiKey;
          _isGeminiConfigured = true;
        }

        _friendNameController.text = tgConfig.friendName;
        _botTokenController.text = tgConfig.botToken;
        _chatIdController.text = tgConfig.chatId;
        _notifyOnDone = tgConfig.notifyOnDone;
        _isTelegramConfigured = tgConfig.isConfigured;

        _isLoading = false;
      });
    }
  }

  Future<void> _saveGeminiKey() async {
    final key = _geminiKeyController.text.trim();
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid Gemini API key.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _isSavingGemini = true);
    await ApiKeyService.saveGeminiApiKey(key);

    if (mounted) {
      setState(() {
        _isSavingGemini = false;
        _isGeminiConfigured = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gemini API key saved securely!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _saveTelegramConfig() async {
    final token = _botTokenController.text.trim();
    final chatId = _chatIdController.text.trim();
    final friendName = _friendNameController.text.trim();

    if (token.isEmpty || chatId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bot Token and Chat ID are required.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _isSavingTelegram = true);

    await TelegramConfigService.saveConfig(
      friendName: friendName,
      botToken: token,
      chatId: chatId,
      notifyOnDone: _notifyOnDone,
    );

    if (mounted) {
      setState(() {
        _isSavingTelegram = false;
        _isTelegramConfigured = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Telegram accountability partner configured!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _sendTestAlert() async {
    final token = _botTokenController.text.trim();
    final chatId = _chatIdController.text.trim();
    final friendName = _friendNameController.text.trim();

    if (token.isEmpty || chatId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter Bot Token & Chat ID first.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _isSendingTestAlert = true);

    final service = TelegramAlertService();
    final result = await service.sendTestAlert(
      botToken: token,
      chatId: chatId,
      friendName: friendName,
    );

    if (mounted) {
      setState(() => _isSendingTestAlert = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor:
              result.success ? AppColors.success : AppColors.danger,
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  void dispose() {
    _geminiKeyController.dispose();
    _friendNameController.dispose();
    _botTokenController.dispose();
    _chatIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings & Integrations'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // ================= SECTION 1: TELEGRAM FRIEND ACCOUNTABILITY =================
                _buildSectionHeader(
                  title: 'FRIEND ACCOUNTABILITY BOT',
                  icon: Icons.send_rounded,
                  accentColor: AppColors.accentAlert,
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isTelegramConfigured
                          ? AppColors.accentAlert.withOpacity(0.5)
                          : AppColors.surfaceBorder,
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.accentAlert.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.crisis_alert_rounded,
                              color: AppColors.accentAlert,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Telegram Missed Deadline Alerts',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _isTelegramConfigured
                                      ? 'Active • Emergency alerts live'
                                      : 'Not Configured • Add partner details',
                                  style: TextStyle(
                                    color: _isTelegramConfigured
                                        ? AppColors.success
                                        : AppColors.warning,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Friend's Name
                      CustomTextField(
                        controller: _friendNameController,
                        labelText: "FRIEND'S NAME",
                        hintText: "e.g. Rohit, Alex (Accountability Partner)",
                        prefixIcon: Icons.person_rounded,
                      ),
                      const SizedBox(height: 14),

                      // Telegram Bot Token
                      CustomTextField(
                        controller: _botTokenController,
                        labelText: 'TELEGRAM BOT TOKEN',
                        hintText: 'e.g. 7123456789:AAHk... from @BotFather',
                        prefixIcon: Icons.smart_toy_rounded,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureBotToken
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: () => setState(
                            () => _obscureBotToken = !_obscureBotToken,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Friend's Telegram Chat ID
                      CustomTextField(
                        controller: _chatIdController,
                        labelText: "FRIEND'S CHAT ID / GROUP ID",
                        hintText: 'e.g. 987654321 from @userinfobot',
                        prefixIcon: Icons.tag_rounded,
                      ),
                      const SizedBox(height: 14),

                      // Notify Friend on Done Toggle
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: AppColors.success,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Notify Friend when Completed',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Switch.adaptive(
                              value: _notifyOnDone,
                              activeColor: AppColors.success,
                              onChanged: (val) =>
                                  setState(() => _notifyOnDone = val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Action Buttons (Save & Test)
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: CustomButton(
                              text: 'Save Partner',
                              icon: Icons.save_rounded,
                              isLoading: _isSavingTelegram,
                              onPressed: _saveTelegramConfig,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 3,
                            child: CustomButton(
                              text: 'Send Test Alert',
                              icon: Icons.send_rounded,
                              isSecondary: true,
                              isLoading: _isSendingTestAlert,
                              onPressed: _sendTestAlert,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Telegram Setup Instructions
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceElevated.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.surfaceBorder),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.help_outline_rounded,
                                  size: 16,
                                  color: AppColors.accentAlert,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'How to setup Telegram Accountability:',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              '1. In Telegram, search for @BotFather and send /newbot.\n'
                              '2. Copy the HTTP API Token into "Telegram Bot Token".\n'
                              '3. Tell your friend to start a chat with your new bot (/start).\n'
                              '4. Ask your friend to forward any message to @userinfobot to get their Chat ID.\n'
                              '5. Paste the Chat ID here and click "Send Test Alert"!',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // ================= SECTION 2: GEMINI AI ROUTINE SCANNER =================
                _buildSectionHeader(
                  title: 'GEMINI 2.5 ROUTINE VISION',
                  icon: Icons.auto_awesome_rounded,
                  accentColor: AppColors.accentCyan,
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isGeminiConfigured
                          ? AppColors.accentCyan.withOpacity(0.5)
                          : AppColors.surfaceBorder,
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.accentCyan.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: AppColors.accentCyan,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Google Gemini API Key',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _isGeminiConfigured
                                      ? 'Active • Ready to scan PDF & Photos'
                                      : 'Not Configured • Add key below',
                                  style: TextStyle(
                                    color: _isGeminiConfigured
                                        ? AppColors.success
                                        : AppColors.warning,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      CustomTextField(
                        controller: _geminiKeyController,
                        labelText: 'GEMINI API KEY',
                        hintText: 'Paste AIzaSy... API Key',
                        prefixIcon: Icons.key_rounded,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureGeminiKey
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            color: AppColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: () => setState(
                            () => _obscureGeminiKey = !_obscureGeminiKey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          text: 'Save Gemini Key',
                          icon: Icons.check_circle_outline_rounded,
                          isLoading: _isSavingGemini,
                          onPressed: _saveGeminiKey,
                        ),
                      ),
                      const SizedBox(height: 14),

                      const Text(
                        'Get a free Gemini API key from aistudio.google.com. Your key stays 100% offline on your device.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
              ],
            ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    required Color accentColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: accentColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: accentColor,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}
