import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'priority.dart';
import '../core/utils/date_time_utils.dart';

class TaskModel {
  final String id;
  final String title;
  final String category;
  final Priority priority;
  final DateTime deadlineTime;
  final bool isCompleted;
  final bool notifyFriendOnMiss;
  final DateTime createdAt;

  TaskModel({
    required this.id,
    required this.title,
    required this.category,
    required this.priority,
    required this.deadlineTime,
    this.isCompleted = false,
    this.notifyFriendOnMiss = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isOverdue => !isCompleted && DateTime.now().isAfter(deadlineTime);

  bool get isDueToday => DateTimeUtils.isToday(deadlineTime);

  String get formattedDeadline => DateTimeUtils.formatDeadline(deadlineTime);

  String get relativeRemaining => DateTimeUtils.getRelativeRemaining(deadlineTime);

  TaskModel copyWith({
    String? id,
    String? title,
    String? category,
    Priority? priority,
    DateTime? deadlineTime,
    bool? isCompleted,
    bool? notifyFriendOnMiss,
    DateTime? createdAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      deadlineTime: deadlineTime ?? this.deadlineTime,
      isCompleted: isCompleted ?? this.isCompleted,
      notifyFriendOnMiss: notifyFriendOnMiss ?? this.notifyFriendOnMiss,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'priority': priority.name,
      'deadlineTime': deadlineTime.toIso8601String(),
      'isCompleted': isCompleted,
      'notifyFriendOnMiss': notifyFriendOnMiss,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      priority: Priority.fromString(map['priority'] as String?),
      deadlineTime: DateTime.parse(map['deadlineTime'] as String),
      isCompleted: map['isCompleted'] as bool? ?? false,
      notifyFriendOnMiss: map['notifyFriendOnMiss'] as bool? ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
    );
  }
}

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 1;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      category: fields[2] as String,
      priority: fields[3] as Priority? ?? Priority.medium,
      deadlineTime: fields[4] as DateTime,
      isCompleted: fields[5] as bool? ?? false,
      notifyFriendOnMiss: fields[6] as bool? ?? false,
      createdAt: fields[7] as DateTime? ?? DateTime.now(),
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer.writeByte(8);
    writer.writeByte(0);
    writer.write(obj.id);
    writer.writeByte(1);
    writer.write(obj.title);
    writer.writeByte(2);
    writer.write(obj.category);
    writer.writeByte(3);
    writer.write(obj.priority);
    writer.writeByte(4);
    writer.write(obj.deadlineTime);
    writer.writeByte(5);
    writer.write(obj.isCompleted);
    writer.writeByte(6);
    writer.write(obj.notifyFriendOnMiss);
    writer.writeByte(7);
    writer.write(obj.createdAt);
  }
}
