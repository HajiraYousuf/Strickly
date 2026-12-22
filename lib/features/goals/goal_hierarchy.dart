
import 'goal_model.dart';

class GoalHierarchy {
  GoalHierarchy._();

  /// A goal cannot be its own parent.
  /// A goal cannot be placed under one of its descendants.
  static bool canSetParent({
    required StricklyGoal goal,
    required String? newParentId,
    required List<StricklyGoal> goals,
  }) {
    if (newParentId == null) return true;
    if (newParentId == goal.id) return false;

    final goalMap = {
      for (final item in goals) item.id: item,
    };

    if (!goalMap.containsKey(newParentId)) return false;

    String? currentId = newParentId;
    final visited = <String>{};

    while (currentId != null) {
      if (!visited.add(currentId)) return false;

      if (currentId == goal.id) return false;

      currentId = goalMap[currentId]?.parentId;
    }

    return true;
  }

  /// Returns direct children of a goal.
  static List<StricklyGoal> childrenOf(
    String goalId,
    List<StricklyGoal> goals,
  ) {
    return goals
        .where((goal) => goal.parentId == goalId)
        .toList();
  }

  /// Returns all descendants without infinite recursion.
  static List<StricklyGoal> descendantsOf(
    String goalId,
    List<StricklyGoal> goals,
  ) {
    final result = <StricklyGoal>[];
    final visited = <String>{goalId};
    final queue = <String>[goalId];

    while (queue.isNotEmpty) {
      final currentId = queue.removeAt(0);

      for (final child in childrenOf(currentId, goals)) {
        if (!visited.add(child.id)) continue;

        result.add(child);
        queue.add(child.id);
      }
    }

    return result;
  }

  /// Returns a goal's ancestors.
  static List<StricklyGoal> ancestorsOf(
    String goalId,
    List<StricklyGoal> goals,
  ) {
    final goalMap = {
      for (final goal in goals) goal.id: goal,
    };

    final result = <StricklyGoal>[];
    final visited = <String>{goalId};

    String? currentId = goalMap[goalId]?.parentId;

    while (currentId != null) {
      if (!visited.add(currentId)) break;

      final parent = goalMap[currentId];
      if (parent == null) break;

      result.add(parent);
      currentId = parent.parentId;
    }

    return result;
  }

  /// Calculates progress from direct children.
  static double childrenProgress(
    String goalId,
    List<StricklyGoal> goals,
  ) {
    final children = childrenOf(goalId, goals);

    if (children.isEmpty) return 0;

    final total = children.fold<double>(
      0,
      (sum, child) => sum + child.progress,
    );

    return total / children.length;
  }

  /// Root goals include standalone goals and goals with missing parents.
  static List<StricklyGoal> roots(List<StricklyGoal> goals) {
    final ids = goals.map((goal) => goal.id).toSet();

    return goals.where((goal) {
      return goal.parentId == null ||
          !ids.contains(goal.parentId);
    }).toList();
  }
}
