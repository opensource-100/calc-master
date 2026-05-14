import 'package:calc_master/core/models/grade_level.dart';

class HomeDashboardData {
  const HomeDashboardData({
    required this.profile,
    required this.summary,
    required this.recentResult,
    required this.todayPractice,
  });

  final HomeProfile profile;
  final HomeSummary summary;
  final HomeRecentResult recentResult;
  final HomeTodayPractice todayPractice;
}

class HomeProfile {
  const HomeProfile({
    required this.profileId,
    required this.displayName,
    required this.gradeLevel,
    this.avatarIndex = 0,
  });

  final String profileId;
  final String displayName;
  final GradeLevel gradeLevel;
  final int avatarIndex;
}

class HomeSummary {
  const HomeSummary({
    required this.streakDays,
    required this.totalSolved,
    required this.totalStars,
    required this.bestStreak,
    required this.latestAchievement,
    this.endlessBestCompletedCount,
  });

  final int streakDays;
  final int totalSolved;
  final int totalStars;
  final int bestStreak;
  final String latestAchievement;
  final int? endlessBestCompletedCount;
}

class HomeRecentResult {
  const HomeRecentResult({
    required this.score,
    required this.accuracy,
    required this.averageSeconds,
    required this.totalCount,
    required this.correctCount,
    required this.completedAt,
  });

  final int score;
  final double accuracy;
  final double averageSeconds;
  final int totalCount;
  final int correctCount;
  final String completedAt;
}

class HomeTodayPractice {
  const HomeTodayPractice({
    required this.title,
    required this.subtitle,
    required this.mode,
    required this.recommendedQuestionCount,
    required this.pendingLabel,
    required this.currentLevel,
    required this.totalLevels,
  });

  final String title;
  final String subtitle;
  final String mode;
  final int recommendedQuestionCount;
  final String pendingLabel;
  final int currentLevel;
  final int totalLevels;
}
