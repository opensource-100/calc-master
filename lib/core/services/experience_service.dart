import 'dart:math';

/// Calculates required experience for a given level.
int requiredExpForLevel(int level) {
  return (100 * pow(1.35, level - 1)).ceil();
}

/// Computes level info from total experience.
Map<String, dynamic> computeLevelFromTotalExperience(int totalExperience) {
  var level = 1;
  var spent = 0;
  var required = requiredExpForLevel(level);

  while (totalExperience >= spent + required) {
    spent += required;
    level += 1;
    required = requiredExpForLevel(level);
  }

  final currentLevelProgressExp = totalExperience - spent;

  return {
    'level': level,
    'currentLevelProgressExp': currentLevelProgressExp,
    'nextLevelRequiredExp': required,
    'experienceToNextLevel': required - currentLevelProgressExp,
  };
}

/// Computes experience gained from a practice session.
int computePracticeExperience({
  required String mode,
  required int correctCount,
  required int totalCount,
  required double accuracy,
  int? stars,
  int? maxStreak,
  int? score,
}) {
  if (mode == 'free') {
    return max(1, 10 + correctCount * 2 + (totalCount * accuracy).floor());
  }

  if (mode == 'level') {
    final starBonusMap = {0: 0, 1: 10, 2: 20, 3: 35};
    return max(
        1, 20 + correctCount * 2 + (starBonusMap[stars ?? 0] ?? 0));
  }

  return max(
    1,
    20 +
        correctCount * 2 +
        ((maxStreak ?? 0) ~/ 5) * 5 +
        (totalCount ~/ 10) * 10,
  );
}
