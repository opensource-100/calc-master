class AchievementSnapshot {
  const AchievementSnapshot({
    required this.totalSolved,
    required this.completedLevels,
    required this.endlessBestStreak,
  });

  final int totalSolved;
  final int completedLevels;
  final int endlessBestStreak;
}
