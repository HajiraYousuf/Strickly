
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'goals_controller.dart';

final goalsControllerProvider =
    ChangeNotifierProvider<GoalsController>((ref) {
  return GoalsController();
});

final allGoalsProvider = Provider((ref) {
  return ref.watch(goalsControllerProvider).goals;
});

final activeGoalsProvider = Provider((ref) {
  return ref.watch(goalsControllerProvider).activeGoals;
});

final completedGoalsProvider = Provider((ref) {
  return ref.watch(goalsControllerProvider).completedGoals;
});

final overdueGoalsProvider = Provider((ref) {
  return ref.watch(goalsControllerProvider).overdueGoals;
});

final rootGoalsProvider = Provider((ref) {
  return ref.watch(goalsControllerProvider).rootGoals;
});

final goalsOverallProgressProvider = Provider<double>((ref) {
  return ref.watch(goalsControllerProvider).overallProgress;
});
