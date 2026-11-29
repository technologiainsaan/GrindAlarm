import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../core/constants/app_colors.dart';

enum Priority {
  high,
  medium,
  low;

  String get displayName {
    switch (this) {
      case Priority.high:
        return 'High';
      case Priority.medium:
        return 'Medium';
      case Priority.low:
        return 'Low';
    }
  }

  Color get color {
    switch (this) {
      case Priority.high:
        return AppColors.priorityHigh;
      case Priority.medium:
        return AppColors.priorityMedium;
      case Priority.low:
        return AppColors.priorityLow;
    }
  }

  IconData get icon {
    switch (this) {
      case Priority.high:
        return Icons.keyboard_double_arrow_up_rounded;
      case Priority.medium:
        return Icons.remove_rounded;
      case Priority.low:
        return Icons.keyboard_arrow_down_rounded;
    }
  }

  static Priority fromString(String? value) {
    if (value == null) return Priority.medium;
    return Priority.values.firstWhere(
      (p) => p.name.toLowerCase() == value.toLowerCase(),
      orElse: () => Priority.medium,
    );
  }
}

class PriorityAdapter extends TypeAdapter<Priority> {
  @override
  final int typeId = 0;

  @override
  Priority read(BinaryReader reader) {
    final index = reader.readByte();
    if (index >= 0 && index < Priority.values.length) {
      return Priority.values[index];
    }
    return Priority.medium;
  }

  @override
  void write(BinaryWriter writer, Priority obj) {
    writer.writeByte(obj.index);
  }
}
