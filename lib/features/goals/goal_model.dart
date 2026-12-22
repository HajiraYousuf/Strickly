
import 'package:flutter/foundation.dart';

enum GoalPeriod {
  yearly,
  quarterly,
  monthly,
  weekly,
  daily,
}

extension GoalPeriodExtension on GoalPeriod {
  String get label {
    switch (this) {
      case GoalPeriod.yearly:
        return 'Yearly';
      case GoalPeriod.quarterly:
        return 'Quarterly';
      case GoalPeriod.monthly:
        return 'Monthly';
      case GoalPeriod.weekly:
        return 'Weekly';
      case GoalPeriod.daily:
        return 'Daily';
    }
  }

  String get singularLabel {
    switch (this) {
      case GoalPeriod.yearly:
        return 'Year';
      case GoalPeriod.quarterly:
        return 'Quarter';
      case GoalPeriod.monthly:
        return 'Month';
      case GoalPeriod.weekly:
        return 'Week';
      case GoalPeriod.daily:
        return 'Day';
    }
  }

  int get order => index;
}

enum GoalStatus {
  notStarted,
  inProgress,
  completed,
  paused,
  cancelled,
}

extension GoalStatusExtension on GoalStatus {
  String get label {
    switch (this) {
      case GoalStatus.notStarted:
        return 'Not started';
      case GoalStatus.inProgress:
        return 'In progress';
      case GoalStatus.completed:
        return 'Completed';
      case GoalStatus.paused:
        return 'Paused';
      case GoalStatus.cancelled:
        return 'Cancelled';
    }
  }
}

@immutable
class GoalMilestone {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime? dueDate;
  final DateTime? completedAt;

  const GoalMilestone({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.dueDate,
    this.completedAt,
  });

  GoalMilestone copyWith({
    String? title,
    bool? isCompleted,
    DateTime? dueDate,
    DateTime? completedAt,
    bool clearDueDate = false,
    bool clearCompletedAt = false,
  }) {
    return GoalMilestone(
      id: id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: clearDueDate ? null : dueDate ?? this.dueDate,
      completedAt: clearCompletedAt
          ? null
          : completedAt ?? this.completedAt,
    );
  }
}

@immutable
class GoalReflection {
  final String id;
  final DateTime createdAt;
  final String whatWentWell;
  final String challenges;
  final String lessonsLearned;
  final String nextSteps;

  const GoalReflection({
    required this.id,
    required this.createdAt,
    this.whatWentWell = '',
    this.challenges = '',
    this.lessonsLearned = '',
    this.nextSteps = '',
  });

  GoalReflection copyWith({
    String? whatWentWell,
    String? challenges,
    String? lessonsLearned,
    String? nextSteps,
  }) {
    return GoalReflection(
      id: id,
      createdAt: createdAt,
      whatWentWell: whatWentWell ?? this.whatWentWell,
      challenges: challenges ?? this.challenges,
      lessonsLearned: lessonsLearned ?? this.lessonsLearned,
      nextSteps: nextSteps ?? this.nextSteps,
    );
  }
}

@immutable
class StricklyGoal {
  final String id;
  final String title;
  final String description;

  /// A goal can exist independently or belong to another goal.
  final String? parentId;

  final GoalPeriod period;
  final GoalStatus status;

  final DateTime createdAt;
  final DateTime startDate;
  final DateTime? deadline;
  final DateTime? completedAt;

  /// Optional measurable progress.
  final double currentValue;
  final double? targetValue;
  final String? unit;

  final List<GoalMilestone> milestones;
  final List<GoalReflection> reflections;

  final int colorValue;
  final String icon;
  final int priority;

  const StricklyGoal({
    required this.id,
    required this.title,
    this.description = '',
    this.parentId,
    required this.period,
    this.status = GoalStatus.notStarted,
    required this.createdAt,
    required this.startDate,
    this.deadline,
    this.completedAt,
    this.currentValue = 0,
    this.targetValue,
    this.unit,
    this.milestones = const [],
    this.reflections = const [],
    this.colorValue = 0xFF72749A,
    this.icon = '🎯',
    this.priority = 2,
  });

  double get progress {
    if (status == GoalStatus.completed) return 1;

    if (targetValue == null || targetValue! <= 0) {
      return 0;
    }

    return (currentValue / targetValue!).clamp(0.0, 1.0);
  }

  int get progressPercentage => (progress * 100).round();

  int get completedMilestones =>
      milestones.where((milestone) => milestone.isCompleted).length;

  int get totalMilestones => milestones.length;

  double get milestoneProgress {
    if (milestones.isEmpty) return 0;
    return completedMilestones / totalMilestones;
  }

  bool get isCompleted => status == GoalStatus.completed;

  bool get isOverdue {
    if (deadline == null || isCompleted) return false;

    final today = DateTime.now();
    final date = DateTime(today.year, today.month, today.day);
    final due = DateTime(
      deadline!.year,
      deadline!.month,
      deadline!.day,
    );

    return due.isBefore(date);
  }

  StricklyGoal copyWith({
    String? title,
    String? description,
    String? parentId,
    bool clearParent = false,
    GoalPeriod? period,
    GoalStatus? status,
    DateTime? startDate,
    DateTime? deadline,
    bool clearDeadline = false,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    double? currentValue,
    double? targetValue,
    bool clearTarget = false,
    String? unit,
    bool clearUnit = false,
    List<GoalMilestone>? milestones,
    List<GoalReflection>? reflections,
    int? colorValue,
    String? icon,
    int? priority,
  }) {
    return StricklyGoal(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      parentId: clearParent ? null : parentId ?? this.parentId,
      period: period ?? this.period,
      status: status ?? this.status,
      createdAt: createdAt,
      startDate: startDate ?? this.startDate,
      deadline: clearDeadline ? null : deadline ?? this.deadline,
      completedAt: clearCompletedAt
          ? null
          : completedAt ?? this.completedAt,
      currentValue: currentValue ?? this.currentValue,
      targetValue: clearTarget ? null : targetValue ?? this.targetValue,
      unit: clearUnit ? null : unit ?? this.unit,
      milestones: milestones ?? this.milestones,
      reflections: reflections ?? this.reflections,
      colorValue: colorValue ?? this.colorValue,
      icon: icon ?? this.icon,
      priority: priority ?? this.priority,
    );
  }
}
