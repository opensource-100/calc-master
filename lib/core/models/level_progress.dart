import 'experience_summary.dart';
import 'level_config.dart';
import 'unlocked_achievement.dart';

/// 关卡进度
class LevelProgress {
  final String levelId;
  final int stars;
  final double? bestAccuracy;
  final int? bestTimeSeconds;
  final int? bestStreak;
  final DateTime? completedAt;
  final int attemptCount;

  LevelProgress({
    required this.levelId,
    required this.stars,
    this.bestAccuracy,
    this.bestTimeSeconds,
    this.bestStreak,
    this.completedAt,
    this.attemptCount = 0,
  });

  factory LevelProgress.fromJson(Map<String, dynamic> json) {
    return LevelProgress(
      levelId: json['levelId'] ?? json['level_id'],
      stars: json['stars'] ?? 0,
      bestAccuracy: (json['bestAccuracy'] ?? json['best_accuracy'])?.toDouble(),
      bestTimeSeconds: json['bestTimeSeconds'] ?? json['best_time_seconds'],
      bestStreak: json['bestStreak'] ?? json['best_streak'],
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'])
          : (json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null),
      attemptCount: json['attemptCount'] ?? json['attempt_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'levelId': levelId,
      'stars': stars,
      'bestAccuracy': bestAccuracy,
      'bestTimeSeconds': bestTimeSeconds,
      'bestStreak': bestStreak,
      'completedAt': completedAt?.toIso8601String(),
      'attemptCount': attemptCount,
    };
  }

  /// 是否已完成（至少 1 星）
  bool get isCompleted => stars > 0;

  /// 是否达到 3 星完美
  bool get isThreeStars => stars == 3;
}

/// 章节进度
class ChapterProgress {
  final int chapterId;
  final int totalStars;
  final int completedLevels;
  final DateTime? unlockedAt;
  final bool isUnlocked;

  ChapterProgress({
    required this.chapterId,
    required this.totalStars,
    required this.completedLevels,
    this.unlockedAt,
    this.isUnlocked = true,
  });

  factory ChapterProgress.fromJson(Map<String, dynamic> json) {
    return ChapterProgress(
      chapterId: json['chapterId'] ?? json['chapter_id'],
      totalStars: json['total_stars'] ?? json['totalStars'] ?? 0,
      completedLevels: json['completed_levels'] ?? json['completedLevels'] ?? 0,
      unlockedAt: json['unlocked_at'] != null
          ? DateTime.parse(json['unlocked_at'])
          : (json['unlockedAt'] != null ? DateTime.parse(json['unlockedAt']) : null),
      isUnlocked: json['isUnlocked'] ?? json['is_unlocked'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chapterId': chapterId,
      'totalStars': totalStars,
      'completedLevels': completedLevels,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'isUnlocked': isUnlocked,
    };
  }

  /// 获取进度百分比
  double get progressPercent => completedLevels / 10; // 假设每章 10 关
}

/// 章节详情（包含关卡列表）
class ChapterWithLevels {
  final int chapterId;
  final String name;
  final int requiredStars;
  final bool isUnlocked;
  final int totalStars;
  final int completedLevels;
  final List<LevelConfig> levels;
  final ChapterProgress? progress;

  ChapterWithLevels({
    required this.chapterId,
    required this.name,
    required this.requiredStars,
    required this.isUnlocked,
    required this.totalStars,
    required this.completedLevels,
    required this.levels,
    this.progress,
  });

  factory ChapterWithLevels.fromJson(Map<String, dynamic> json) {
    return ChapterWithLevels(
      chapterId: json['chapterId'] ?? json['chapter_id'],
      name: json['name'],
      requiredStars: json['requiredStars'] ?? json['required_stars'] ?? 15,
      isUnlocked: json['isUnlocked'] ?? json['is_unlocked'] ?? true,
      totalStars: json['totalStars'] ?? json['total_stars'] ?? 0,
      completedLevels: json['completedLevels'] ?? json['completed_levels'] ?? 0,
      levels: (json['levels'] as List<dynamic>?)
              ?.map((e) => LevelConfig.fromJson(e))
              .toList() ??
          [],
      progress: json['progress'] != null
          ? ChapterProgress.fromJson(json['progress'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chapterId': chapterId,
      'name': name,
      'requiredStars': requiredStars,
      'isUnlocked': isUnlocked,
      'totalStars': totalStars,
      'completedLevels': completedLevels,
      'levels': levels.map((e) => e.toJson()).toList(),
      'progress': progress?.toJson(),
    };
  }
}

/// 关卡提交响应
class LevelSubmissionResponse {
  final int stars;
  final int score; // 后端计算的分数
  final double accuracy; // 后端计算的正确率
  final Map<int, StarRule> starRules; // 星级规则（用于前端显示判断依据）
  final List<UnlockedAchievement> unlockedAchievements;
  final bool chapterUnlocked;
  final LevelResult result;
  final ExperienceSummary? experience;

  LevelSubmissionResponse({
    required this.stars,
    required this.score,
    required this.accuracy,
    required this.starRules,
    required this.unlockedAchievements,
    required this.chapterUnlocked,
    required this.result,
    this.experience,
  });

  factory LevelSubmissionResponse.fromJson(Map<String, dynamic> json) {
    return LevelSubmissionResponse(
      stars: json['stars'] ?? 0,
      score: json['score'] ?? 0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0,
      starRules: (json['starRules'] as Map<String, dynamic>?)?.map(
        (k, v) => MapEntry(int.parse(k), StarRule.fromJson(v)),
      ) ?? {},
      unlockedAchievements: (json['unlockedAchievements'] as List<dynamic>?)
              ?.map((e) => UnlockedAchievement.fromJson(e))
              .toList() ??
          [],
      chapterUnlocked: json['chapterUnlocked'] ?? json['chapter_unlocked'] ?? false,
      result: LevelResult.fromJson(json['result']),
      experience: json['experience'] is Map<String, dynamic>
          ? ExperienceSummary.fromJson(json['experience'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stars': stars,
      'score': score,
      'accuracy': accuracy,
      'unlockedAchievements': unlockedAchievements.map((e) => {
        'id': e.id,
        'name': e.name,
        'description': e.description,
        'category': e.category,
        'icon': e.icon,
        'unlockedAt': e.unlockedAt.toIso8601String(),
      }).toList(),
      'chapterUnlocked': chapterUnlocked,
      'result': result.toJson(),
      'experience': experience?.toJson(),
    };
  }
}
