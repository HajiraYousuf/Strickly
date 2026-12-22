
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'goal_model.dart';
import 'goal_hierarchy.dart';
import 'goal_validation.dart';

class GoalsController extends ChangeNotifier {
  GoalsController({List<StricklyGoal>? initialGoals})
      : _goals = List<StricklyGoal>.from(initialGoals ?? []);

  final Uuid _uuid = const Uuid();

  final List<StricklyGoal> _goals;

  List<StricklyGoal> get goals => List.unmodifiable(_goals);

  List<StricklyGoal> get activeGoals => _goals
      .where((goal) =>
          goal.status == GoalStatus.inProgress ||
          goal.status == GoalStatus.notStarted)
      .toList();

  List<StricklyGoal> get completedGoals => _goals
      .where((goal) => goal.status == GoalStatus.completed)
      .toList();

  List<StricklyGoal> get overdueGoals =>
      _goals.where((goal) => goal.isOverdue).toList();

  List<StricklyGoal> get rootGoals =>
      GoalHierarchy.roots(_goals);

  int get totalGoals => _goals.length;

  int get totalCompleted => completedGoals.length;

  int get totalActive => activeGoals.length;

  double get overallProgress {
    if (_goals.isEmpty) return 0;

    final total = _goals.fold<double>(
      0,
      (sum, goal) => sum + goal.progress,
    );

    return total / _goals.length;
  }

  StricklyGoal? findById(String id) {
    for (final goal in _goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  List<StricklyGoal> goalsByPeriod(GoalPeriod period) {
    return _goals.where((goal) => goal.period == period).toList();
  }

  List<StricklyGoal> childrenOf(String goalId) {
    return GoalHierarchy.childrenOf(goalId, _goals);
  }

  List<StricklyGoal> descendantsOf(String goalId) {
    return GoalHierarchy.descendantsOf(goalId, _goals);
  }

  List<StricklyGoal> availableParents({
    required String goalId,
    required GoalPeriod childPeriod,
  }) {
    final goal = findById(goalId);
    if (goal == null) return [];

    final descendants = descendantsOf(goalId)
        .map((item) => item.id)
        .toSet();

    return _goals.where((candidate) {
      if (candidate.id == goalId) return false;
      if (descendants.contains(candidate.id)) return false;
      if (candidate.status == GoalStatus.cancelled) return false;

      // A parent must be a broader period than its child.
      // Intermediate periods may be skipped.
      return candidate.period.order < childPeriod.order;
    }).toList();
  }

  GoalValidationResult addGoal(StricklyGoal goal) {
    final validation = GoalValidation.validate(
      goal: goal,
      existingGoals: _goals,
    );

    if (!validation.isValid) return validation;

    _goals.add(goal);
    notifyListeners();

    return const GoalValidationResult.valid();
  }

  GoalValidationResult createGoal({
    required String title,
    required GoalPeriod period,
    String description = '',
    String? parentId,
    DateTime? startDate,
    DateTime? deadline,
    double? targetValue,
    String? unit,
    int colorValue = 0xFF72749A,
    String icon = '🎯',
    int priority = 2,
  }) {
    final now = DateTime.now();

    final goal = StricklyGoal(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
      parentId: parentId,
      period: period,
      createdAt: now,
      startDate: startDate ?? now,
      deadline: deadline,
      targetValue: targetValue,
      unit: unit,
      colorValue: colorValue,
      icon: icon,
      priority: priority,
      status: GoalStatus.notStarted,
    );

    return addGoal(goal);
  }

  GoalValidationResult updateGoal(StricklyGoal updatedGoal) {
    final index = _goals.indexWhere(
      (goal) => goal.id == updatedGoal.id,
    );

    if (index == -1) {
      return const GoalValidationResult.invalid(
        'Goal not found.',
      );
    }

    final validation = GoalValidation.validateUpdate(
      updatedGoal: updatedGoal,
      existingGoals: _goals,
    );

    if (!validation.isValid) return validation;

    _goals[index] = updatedGoal;
    notifyListeners();

    return const GoalValidationResult.valid();
  }

  bool deleteGoal(String goalId) {
    final index = _goals.indexWhere(
      (goal) => goal.id == goalId,
    );

    if (index == -1) return false;

    final deletedGoal = _goals[index];

    // Preserve the hierarchy by moving direct children
    // to the deleted goal's parent.
    for (var i = 0; i < _goals.length; i++) {
      if (_goals[i].parentId == goalId) {
        _goals[i] = _goals[i].copyWith(
          parentId: deletedGoal.parentId,
          clearParent: deletedGoal.parentId == null,
        );
      }
    }

    _goals.removeAt(index);
    notifyListeners();

    return true;
  }

  GoalValidationResult setParent({
    required String goalId,
    required String? parentId,
  }) {
    final goal = findById(goalId);

    if (goal == null) {
      return const GoalValidationResult.invalid(
        'Goal not found.',
      );
    }

    if (!GoalHierarchy.canSetParent(
      goal: goal,
      newParentId: parentId,
      goals: _goals,
    )) {
      return const GoalValidationResult.invalid(
        'This parent relationship is not allowed.',
      );
    }

    final updated = goal.copyWith(
      parentId: parentId,
      clearParent: parentId == null,
    );

    return updateGoal(updated);
  }

  bool updateProgress({
    required String goalId,
    required double value,
  }) {
    final goal = findById(goalId);

    if (goal == null || goal.isCompleted || value < 0) {
      return false;
    }

    final updatedValue = value;
    final reachedTarget = goal.targetValue != null &&
        updatedValue >= goal.targetValue!;

    final updated = goal.copyWith(
      currentValue: updatedValue,
      status: reachedTarget
          ? GoalStatus.completed
          : GoalStatus.inProgress,
      completedAt: reachedTarget ? DateTime.now() : null,
      clearCompletedAt: !reachedTarget,
    );

    return updateGoal(updated).isValid;
  }

  bool addProgress({
    required String goalId,
    required double amount,
  }) {
    final goal = findById(goalId);

    if (goal == null || amount <= 0 || goal.isCompleted) {
      return false;
    }

    return updateProgress(
      goalId: goalId,
      value: goal.currentValue + amount,
    );
  }

  bool completeGoal(String goalId) {
    final goal = findById(goalId);
    if (goal == null) return false;

    final updated = goal.copyWith(
      status: GoalStatus.completed,
      completedAt: DateTime.now(),
    );

    return updateGoal(updated).isValid;
  }

  bool reopenGoal(String goalId) {
    final goal = findById(goalId);
    if (goal == null) return false;

    // Preserve existing progress when reopening.
    final updated = goal.copyWith(
      status: goal.currentValue > 0
          ? GoalStatus.inProgress
          : GoalStatus.notStarted,
      clearCompletedAt: true,
    );

    return updateGoal(updated).isValid;
  }

  bool changeStatus({
    required String goalId,
    required GoalStatus status,
  }) {
    final goal = findById(goalId);
    if (goal == null) return false;

    final updated = goal.copyWith(
      status: status,
      completedAt: status == GoalStatus.completed
          ? DateTime.now()
          : null,
      clearCompletedAt: status != GoalStatus.completed,
    );

    return updateGoal(updated).isValid;
  }

  bool addMilestone({
    required String goalId,
    required String title,
    DateTime? dueDate,
  }) {
    final goal = findById(goalId);

    if (goal == null || title.trim().isEmpty) return false;

    final milestone = GoalMilestone(
      id: _uuid.v4(),
      title: title.trim(),
      dueDate: dueDate,
    );

    final updated = goal.copyWith(
      milestones: [...goal.milestones, milestone],
    );

    return updateGoal(updated).isValid;
  }

  bool toggleMilestone({
    required String goalId,
    required String milestoneId,
  }) {
    final goal = findById(goalId);
    if (goal == null) return false;

    final index = goal.milestones.indexWhere(
      (item) => item.id == milestoneId,
    );

    if (index == -1) return false;

    final milestones = [...goal.milestones];
    final current = milestones[index];
    final completed = !current.isCompleted;

    milestones[index] = current.copyWith(
      isCompleted: completed,
      completedAt: completed ? DateTime.now() : null,
      clearCompletedAt: !completed,
    );

    final updated = goal.copyWith(milestones: milestones);

    return updateGoal(updated).isValid;
  }

  bool deleteMilestone({
    required String goalId,
    required String milestoneId,
  }) {
    final goal = findById(goalId);
    if (goal == null) return false;

    final milestones = goal.milestones
        .where((item) => item.id != milestoneId)
        .toList();

    if (milestones.length == goal.milestones.length) {
      return false;
    }

    return updateGoal(
      goal.copyWith(milestones: milestones),
    ).isValid;
  }

  bool addReflection({
    required String goalId,
    String whatWentWell = '',
    String challenges = '',
    String lessonsLearned = '',
    String nextSteps = '',
  }) {
    final goal = findById(goalId);
    if (goal == null) return false;

    final reflection = GoalReflection(
      id: _uuid.v4(),
      createdAt: DateTime.now(),
      whatWentWell: whatWentWell.trim(),
      challenges: challenges.trim(),
      lessonsLearned: lessonsLearned.trim(),
      nextSteps: nextSteps.trim(),
    );

    return updateGoal(
      goal.copyWith(
        reflections: [...goal.reflections, reflection],
      ),
    ).isValid;
  }

  bool deleteReflection({
    required String goalId,
    required String reflectionId,
  }) {
    final goal = findById(goalId);
    if (goal == null) return false;

    final reflections = goal.reflections
        .where((item) => item.id != reflectionId)
        .toList();

    if (reflections.length == goal.reflections.length) {
      return false;
    }

    return updateGoal(
      goal.copyWith(reflections: reflections),
    ).isValid;
  }

  List<StricklyGoal> search(String query) {
    final value = query.trim().toLowerCase();

    if (value.isEmpty) return goals;

    return _goals.where((goal) {
      return goal.title.toLowerCase().contains(value) ||
          goal.description.toLowerCase().contains(value) ||
          goal.period.label.toLowerCase().contains(value);
    }).toList();
  }

  List<StricklyGoal> filter({
    GoalPeriod? period,
    GoalStatus? status,
    bool overdueOnly = false,
  }) {
    return _goals.where((goal) {
      if (period != null && goal.period != period) {
        return false;
      }

      if (status != null && goal.status != status) {
        return false;
      }

      if (overdueOnly && !goal.isOverdue) {
        return false;
      }

      return true;
    }).toList();
  }
}
