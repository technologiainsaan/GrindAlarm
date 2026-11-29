# 🔊 GrindAlarm Audio Assets

This directory contains `alarm.mp3`, used for sounding the maximum-volume accountability alarm at task deadlines.

### Customizing the Alarm Sound
You can drop any `.mp3` file into this folder named `alarm.mp3` (e.g., intense siren, gym horn, drill sergeant wake-up alarm).
Ensure the asset is listed under `flutter -> assets` in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/alarm.mp3
```
