
import 'goal_model.dart';
import 'goal_hierarchy.dart';

class GoalValidationResult {
  final bool isValid;
  final String? error;

  const GoalValidationResult._({
    required this.isValid,
    this.error,
  });

  const GoalValidationResult.valid()
      : this._(isValid: true);

  const GoalValidationResult.invalid(String message)
      : this._(isValid: false, error: message);
}

class GoalValidation {
  GoalValidation._();

  static GoalValidationResult validate({
    required StricklyGoal goal,
    required List<StricklyGoal> existingGoals,
  }) {
    if (goal.title.trim().isEmpty) {
      return const GoalValidationResult.invalid(
        'Please enter a goal title.',
      );
    }

    if (goal.deadline != null &&
        goal.deadline!.isBefore(goal.startDate)) {
      return const GoalValidationResult.invalid(
        'Deadline cannot be before the start date.',
      );
    }

    if (goal.currentValue < 0) {
      return const GoalValidationResult.invalid(
        'Progress cannot be negative.',
      );
    }

    if (goal.targetValue != null && goal.targetValue! <= 0) {
      return const GoalValidationResult.invalid(
        'Target must be greater than zero.',
      );
    }

    final duplicateId = existingGoals.any(
      (item) => item.id == goal.id,
    );

    if (duplicateId) {
      return const GoalValidationResult.invalid(
        'A goal with this ID already exists.',
      );
    }

    final canSetParent = GoalHierarchy.canSetParent(
      goal: goal,
      newParentId: goal.parentId,
      goals: existingGoals,
    );

    if (!canSetParent) {
      return const GoalValidationResult.invalid(
        'This parent relationship is not allowed.',
      );
    }

    return const GoalValidationResult.valid();
  }


static GoalValidationResult validateUpdate({
  required StricklyGoal updatedGoal,
  required List<StricklyGoal> existingGoals,
}) {
  final original = existingGoals.where(
    (item) => item.id == updatedGoal.id,
  );

  if (original.isEmpty) {
    return const GoalValidationResult.invalid(
      'Goal not found.',
    );
  }

  if (updatedGoal.title.trim().isEmpty) {
    return const GoalValidationResult.invalid(
      'Please enter a goal title.',
    );
  }

  if (updatedGoal.deadline != null &&
      updatedGoal.deadline!.isBefore(updatedGoal.startDate)) {
    return const GoalValidationResult.invalid(
      'Deadline cannot be before the start date.',
    );
  }

  if (updatedGoal.currentValue < 0) {
    return const GoalValidationResult.invalid(
      'Progress cannot be negative.',
    );
  }

  if (updatedGoal.targetValue != null &&
      updatedGoal.targetValue! <= 0) {
    return const GoalValidationResult.invalid(
      'Target must be greater than zero.',
    );
  }

  if (!GoalHierarchy.canSetParent(
    goal: updatedGoal,
    newParentId: updatedGoal.parentId,
    goals: existingGoals,
  )) {
    return const GoalValidationResult.invalid(
      'This parent relationship would create a circular structure.',
    );
  }

  return const GoalValidationResult.valid();
}
}
