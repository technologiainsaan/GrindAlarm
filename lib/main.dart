import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/constants/app_themes.dart';
import 'providers/task_provider.dart';
import 'screens/alarm_ring/alarm_ring_screen.dart';
import 'screens/home/home_screen.dart';
import 'services/accountability_service.dart';
import 'services/alarm_service.dart';
import 'services/hive_storage_service.dart';
import 'services/telegram_alert_service.dart';

// Global Navigator Key for opening AlarmRingScreen from background alarm stream
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure Status bar and Navigation bar for pure dark theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize Services
  final storageService = HiveStorageService();
  final alarmService = NativeAlarmService();
  final accountabilityService = TelegramAccountabilityService();
  final telegramAlertService = TelegramAlertService();

  final taskProvider = TaskProvider(
    storageService: storageService,
    alarmService: alarmService,
    accountabilityService: accountabilityService,
    telegramAlertService: telegramAlertService,
  );

  // Load persisted tasks and init Hive + Alarm + Telegram
  await taskProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<TaskProvider>.value(value: taskProvider),
      ],
      child: const GrindAlarmApp(),
    ),
  );
}

class GrindAlarmApp extends StatefulWidget {
  const GrindAlarmApp({super.key});

  @override
  State<GrindAlarmApp> createState() => _GrindAlarmAppState();
}

class _GrindAlarmAppState extends State<GrindAlarmApp> {
  StreamSubscription? _ringSubscription;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<TaskProvider>();

      // Request exact alarm and notification permissions on startup
      await provider.requestPermissions();

      // Listen to alarm trigger stream
      _ringSubscription = provider.alarmService.ringStream.listen((alarmSettings) async {
        final task = provider.getTaskByAlarmId(alarmSettings.id);

        // Send Telegram Missed Deadline Alert automatically if notifyFriendOnMiss is enabled
        if (task != null && task.notifyFriendOnMiss && !task.isCompleted) {
          debugPrint('[GrindAlarmApp] Triggering Telegram missed deadline alert for "${task.title}"');
          provider.sendTelegramMissedAlert(task);
        }

        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => AlarmRingScreen(
              alarmId: alarmSettings.id,
              task: task,
            ),
            fullscreenDialog: true,
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    _ringSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppThemes.darkTheme,
      home: const HomeScreen(),
    );
  }
}
