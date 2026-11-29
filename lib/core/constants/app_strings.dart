class AppStrings {
  static const String appName = 'GrindAlarm';
  static const String appTagline = 'Lock In. Beat Deadlines. No Excuses.';

  // Default Categories
  static const String categoryWorkout = 'Workout';
  static const String categorySyllabus = 'Syllabus';
  static const String categoryGrindWork = 'Grind Work';
  static const String categoryAssignment = 'Assignment';

  static const List<String> defaultCategories = [
    categoryWorkout,
    categorySyllabus,
    categoryGrindWork,
    categoryAssignment,
  ];

  // Labels & Messages
  static const String todaysProgress = "Today's Grind Progress";
  static const String noTasksTitle = "No Grinds Active";
  static const String noTasksSubtitle = "Add a mission to get moving. Clock is ticking.";
  static const String ringLoudAlarmLabel = "Ring Loud Alarm + Alert Friend if Missed";
  static const String ringLoudAlarmDesc = "Sounds high-volume accountability alarm at deadline and preps Telegram accountability bot alerts.";
}
