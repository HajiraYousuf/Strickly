
import 'package:flutter/material.dart';

class RoutineTask {
  String id;
  String name;
  String description;
  int duration;
  Color color;
  bool completed;
  bool isHabit;

  RoutineTask({
    required this.id,
    required this.name,
    this.description = '',
    this.duration = 60,
    this.color = const Color(0xFF72749A),
    this.completed = false,
    this.isHabit = false,
  });

  String get formattedDuration {
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;

    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m ${seconds}s';
    return '${seconds}s';
  }

  RoutineTask copyWith({
    String? name,
    String? description,
    int? duration,
    Color? color,
    bool? completed,
    bool? isHabit,
  }) {
    return RoutineTask(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      duration: duration ?? this.duration,
      color: color ?? this.color,
      completed: completed ?? this.completed,
      isHabit: isHabit ?? this.isHabit,
    );
  }
}

class Routine {
  String id;
  String name;
  String description;
  String category;
  Color color;
  IconData icon;
  String priority;
  String frequency;
  TimeOfDay startTime;
  TimeOfDay endTime;
  bool reminders;
  List<int> days;
  List<RoutineTask> tasks;
  int streak;
  int perfectDays;

  Routine({
    required this.id,
    required this.name,
    this.description = '',
    this.category = 'Other',
    this.color = const Color(0xFF72749A),
    this.icon = Icons.wb_sunny_rounded,
    this.priority = 'None',
    this.frequency = 'Daily',
    this.startTime = const TimeOfDay(hour: 7, minute: 0),
    this.endTime = const TimeOfDay(hour: 8, minute: 0),
    this.reminders = true,
    List<int>? days,
    List<RoutineTask>? tasks,
    this.streak = 0,
    this.perfectDays = 0,
  })  : days = days ?? [1, 2, 3, 4, 5, 6, 7],
        tasks = tasks ?? [];

  int get totalDuration =>
      tasks.fold(0, (total, task) => total + task.duration);

  int get completedCount =>
      tasks.where((task) => task.completed).length;

  double get progress =>
      tasks.isEmpty ? 0 : completedCount / tasks.length;

  String get formattedDuration {
    final hours = totalDuration ~/ 3600;
    final minutes = (totalDuration % 3600) ~/ 60;

    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes} min';
  }

  Routine copyWith({
    String? name,
    String? description,
    String? category,
    Color? color,
    IconData? icon,
    String? priority,
    String? frequency,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    bool? reminders,
    List<int>? days,
    List<RoutineTask>? tasks,
  }) {
    return Routine(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      priority: priority ?? this.priority,
      frequency: frequency ?? this.frequency,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      reminders: reminders ?? this.reminders,
      days: days ?? List<int>.from(this.days),
      tasks: tasks ?? List<RoutineTask>.from(this.tasks),
      streak: streak,
      perfectDays: perfectDays,
    );
  }
}
