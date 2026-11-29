# ⚡ GrindAlarm

> **Lock In. Beat Deadlines. No Excuses.**
> A minimalist dark-mode Flutter Android application for daily task tracking, strict accountability, and deadline alarms.

---

## 📱 Features (Phase 1, Phase 2, Phase 3 & Phase 4)

1. **Automatic Friend Accountability via Telegram Bot API (Phase 4)**:
   - Configurable in `SettingsScreen`: Friend's Name, Telegram Bot Token, Friend's Chat ID, and "Notify Friend on Done" toggle.
   - **"Send Test Alert"**: Verifies connection with a live test message to your accountability partner.
   - **Emergency Missed Deadline Trigger**: When an alarm rings for any uncompleted task with `notifyFriendOnMiss: true`, immediately sends:
     `🚨 Missed Deadline Alert! Task: [Title] | Category: [Category] | Priority: [Priority] | Deadline: [Time]. Call or text them to get it done!`
   - **Success Confirmation Trigger**: Optional automatic confirmation message sent when a mission is marked as done (`✅ MISSION CRUSHED!`).
   - **Offline Queue & Reconnection Auto-Retry**: If the phone is offline or without cellular signal when the deadline arrives, alerts are preserved in an offline persistent queue in `SharedPreferences`. Once internet connectivity restores (`connectivity_plus`), the queue is automatically flushed and alerts dispatched.

2. **AI Routine & Timetable Scanner (Phase 3)**:
   - Uses **Gemini 2.5 Flash** REST API (`gemini-2.5-flash:generateContent`) with native structured JSON generation (`response_mime_type: "application/json"`).
   - Supports handwritten timetable photos (via Camera or Gallery using `image_picker`) and digital syllabus PDF documents (via `file_picker`).
   - Converts files to base64, auto-detects study blocks, workouts, and assignments, extracting title, category, priority, and exact 24-hour deadline times.
   - **RoutinePreviewScreen**: Interactive review table where users can edit task titles, cycle priorities, deselect unwanted tasks, and batch import directly into Hive with auto-scheduled exact alarms.
   - **SettingsScreen**: Secure local offline storage of user's Google Gemini API key via `shared_preferences`.
   - Comprehensive error handling with dark-mode SnackBars for missing API keys, rate limits, network timeouts, and malformed inputs.

2. **Native Android Loud Alarm System (Phase 2)**:
   - Built on `alarm: ^4.0.8` and `permission_handler: ^11.3.1`.
   - Full-volume audio playback with looping and vibration that cuts through silent/vibrate mode.
   - Exact alarm scheduling using Android 12+ `SCHEDULE_EXACT_ALARM` and `USE_EXACT_ALARM`.
   - Foreground service (`FOREGROUND_SERVICE_MEDIA_PLAYBACK`) and full-screen intent (`USE_FULL_SCREEN_INTENT`).
   - Auto-cancel: Completing a mission before its deadline automatically terminates and clears the scheduled alarm.
   - Dedicated full-screen **AlarmRingScreen**:
     - Pulsing red alert visuals and high-intensity mission banner.
     - Displays task title, category, and priority level.
     - **"Mark as Done & Stop Alarm"**: Halts audio immediately and records mission as completed in Hive.
     - **"Snooze 10 Minutes"**: Reschedules alarm 10 minutes forward.

2. **Persistent Offline Storage (Hive DB)**:
   - High-performance, zero-latency local database storage using Hive.
   - Tasks and custom categories persist across app restarts without internet access.
   - Initial sample grinds seeded on first launch.

2. **Full-Featured Task Model**:
   - `id`: Unique identifier (UUID).
   - `title`: Grind mission objective.
   - `category`: Default options (*Workout*, *Syllabus*, *Grind Work*, *Assignment*) + custom user categories.
   - `priority`: *High* (Red `#FF453A`), *Medium* (Orange `#FF9F0A`), *Low* (Green `#30D158`).
   - `deadlineTime`: Exact date and time picker with quick presets (+1h, +3h, Tonight 11:59 PM, Tomorrow 9:00 AM).
   - `isCompleted`: Checkbox completion with strikethrough and progress recalculation.
   - `notifyFriendOnMiss`: "Ring Loud Alarm + Alert Friend if Missed" toggle.

3. **Minimalist Pure Dark UI**:
   - Pure dark OLED background (`#0E0E10`).
   - Subtle surface cards (`#1A1A1E`) with subtle borders (`#2C2C34`).
   - Priority accent stripes and badges.

4. **Home Screen Analytics & Controls**:
   - **Today's Grind Progress Card**: Animated progress bar, completion percentage, motivational status badge (*LOCKED IN*, *CRUSHING IT*, *UNSTOPPABLE*), and count pills (Completed, Pending, Overdue).
   - **Horizontal Category Filter Bar**: Filter by category or tap `+ Category` to create custom categories.
   - **Priority Filter & Sorter**: Filter by High/Medium/Low and sort by Earliest Deadline or Priority level.
   - **Gestures**: Tap card to edit, swipe card to delete with undo action snackbar.

5. **Modular Architecture**:
   - **Models**: Independent entities with Hive TypeAdapters (`lib/models/`).
   - **Services**: Abstracted service interfaces (`StorageService`, `AlarmService`, `AccountabilityService`, `GeminiScannerService`) in `lib/services/`.
   - **State Management**: `TaskProvider` (`lib/providers/task_provider.dart`) implementing reactive change notification.
   - **Screens & Widgets**: Decomposed atomic components in `lib/screens/` and `lib/widgets/`.

---

## 📂 Project Architecture

```
lib/
├── main.dart                                   # Application entrypoint & MultiProvider setup
├── core/
│   ├── constants/
│   │   ├── app_colors.dart                     # Pure dark #0E0E10 palette, subtle cards #1A1A1E, priority colors
│   │   ├── app_strings.dart                    # App copy & default categories
│   │   └── app_themes.dart                     # Material3 dark theme config
│   └── utils/
│       └── date_time_utils.dart                # Relative remaining time & deadline formatters
├── models/
│   ├── priority.dart                           # Priority enum & Hive TypeAdapter
│   └── task_model.dart                         # Task entity & Hive TypeAdapter
├── services/
│   ├── storage_service.dart                    # Abstract local storage interface
│   ├── hive_storage_service.dart               # Hive implementation for tasks & categories
│   ├── alarm_service.dart                      # Modular interface ready for Android AlarmManager
│   ├── accountability_service.dart             # Modular interface ready for Telegram bot alerts
│   └── gemini_scanner_service.dart             # Modular interface ready for Gemini PDF/photo scan
├── providers/
│   └── task_provider.dart                      # Reactive state provider
├── screens/
│   ├── home/
│   │   ├── home_screen.dart                    # Main dashboard
│   │   └── widgets/
│   │       ├── progress_card.dart              # Progress bar & motivational badge
│   │       ├── category_filter_bar.dart        # Horizontal category filter chips
│   │       ├── priority_sort_bar.dart          # Priority filter & sorting sheet
│   │       ├── task_card.dart                  # Task card with priority stripe & actions
│   │       └── empty_task_view.dart            # Minimalist zero-state view
│   └── task_editor/
│       ├── add_edit_task_screen.dart           # Task creation & editing screen
│       └── widgets/
│           ├── category_selector.dart          # Category choice chips & custom adder
│           ├── priority_selector.dart          # High / Medium / Low segmented selector
│           ├── deadline_picker.dart            # Date/time pickers & quick presets
│           └── accountability_toggle.dart      # "Ring Loud Alarm + Alert Friend" card
└── widgets/
    ├── custom_button.dart                      # Styled action buttons
    └── custom_text_field.dart                  # Themed form inputs
```

---

## 🚀 How to Run

1. **Install dependencies**:
   ```bash
   flutter pub get
   ```

2. **Run on Android device or emulator**:
   ```bash
   flutter run
   ```

3. **Build Android APK**:
   ```bash
   flutter build apk --release
   ```

---

## 🔮 Next Steps (Phases 2 & 3)

The codebase has been designed with modular service interfaces to plug in:
- **Native Android Exact Alarms**: Implement `AlarmService` via `android_alarm_manager_plus` / native foreground service to sound high-volume alarms even if device is in Do Not Disturb.
- **Gemini PDF / Photo Routine Scanner**: Implement `GeminiScannerService` using the Gemini API to scan syllabus PDFs and timetable photos directly into Grind missions.
- **Telegram Bot Friend Alerts**: Implement `AccountabilityService` to broadcast missed deadline shame notifications to an accountability partner or Telegram group.
