class AchievementStatusResponse {
  const AchievementStatusResponse({
    required this.summary,
    required this.categories,
  });

  final AchievementStatusSummary summary;
  final List<AchievementStatusCategory> categories;

  factory AchievementStatusResponse.fromJson(Map<String, dynamic> json) {
    return AchievementStatusResponse(
      summary: AchievementStatusSummary.fromJson(
        json['summary'] as Map<String, dynamic>,
      ),
      categories: (json['categories'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(AchievementStatusCategory.fromJson)
          .toList(growable: false),
    );
  }
}

class AchievementStatusSummary {
  const AchievementStatusSummary({
    required this.total,
    required this.unlocked,
    required this.habitsUnlocked,
    required this.progressUnlocked,
    required this.challengesUnlocked,
    required this.latestUnlockedAchievementId,
  });

  final int total;
  final int unlocked;
  final int habitsUnlocked;
  final int progressUnlocked;
  final int challengesUnlocked;
  final String? latestUnlockedAchievementId;

  factory AchievementStatusSummary.fromJson(Map<String, dynamic> json) {
    return AchievementStatusSummary(
      total: json['total'] as int,
      unlocked: json['unlocked'] as int,
      habitsUnlocked: json['habitsUnlocked'] as int? ?? 0,
      progressUnlocked: json['progressUnlocked'] as int? ?? 0,
      challengesUnlocked: json['challengesUnlocked'] as int? ?? 0,
      latestUnlockedAchievementId:
          json['latestUnlockedAchievementId'] as String?,
    );
  }
}

class AchievementStatusCategory {
  const AchievementStatusCategory({
    required this.id,
    required this.label,
    required this.highlightAchievementId,
    required this.achievements,
  });

  final String id;
  final String label;
  final String? highlightAchievementId;
  final List<AchievementStatusItem> achievements;

  factory AchievementStatusCategory.fromJson(Map<String, dynamic> json) {
    return AchievementStatusCategory(
      id: json['id'] as String,
      label: json['label'] as String,
      highlightAchievementId: json['highlightAchievementId'] as String?,
      achievements: (json['achievements'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(AchievementStatusItem.fromJson)
          .toList(growable: false),
    );
  }

  AchievementStatusItem? get highlightAchievement {
    for (final achievement in achievements) {
      if (achievement.id == highlightAchievementId) {
        return achievement;
      }
    }
    return achievements.isEmpty ? null : achievements.first;
  }
}

class AchievementStatusItem {
  const AchievementStatusItem({
    required this.id,
    required this.category,
    required this.name,
    required this.description,
    required this.icon,
    required this.isUnlocked,
    required this.unlockedAt,
    required this.progressCurrent,
    required this.progressTarget,
    required this.statusLabel,
    required this.progressLabel,
    required this.isHighlighted,
  });

  final String id;
  final String category;
  final String name;
  final String description;
  final String icon;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final num? progressCurrent;
  final num? progressTarget;
  final String statusLabel;
  final String progressLabel;
  final bool isHighlighted;

  factory AchievementStatusItem.fromJson(Map<String, dynamic> json) {
    return AchievementStatusItem(
      id: json['id'] as String,
      category: json['category'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] == null
          ? null
          : DateTime.parse(json['unlockedAt'] as String),
      progressCurrent: json['progressCurrent'] as num?,
      progressTarget: json['progressTarget'] as num?,
      statusLabel: json['statusLabel'] as String? ?? '',
      progressLabel: json['progressLabel'] as String? ?? '',
      isHighlighted: json['isHighlighted'] as bool? ?? false,
    );
  }
}
