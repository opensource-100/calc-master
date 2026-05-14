class ExperienceSummary {
  const ExperienceSummary({
    required this.gained,
    required this.totalExperience,
    required this.level,
    required this.currentLevelProgressExp,
    required this.nextLevelRequiredExp,
    required this.experienceToNextLevel,
    required this.sourceType,
  });

  final int gained;
  final int totalExperience;
  final int level;
  final int currentLevelProgressExp;
  final int nextLevelRequiredExp;
  final int experienceToNextLevel;
  final String sourceType;

  factory ExperienceSummary.fromJson(Map<String, dynamic> json) {
    return ExperienceSummary(
      gained: (json['gained'] as num?)?.toInt() ?? 0,
      totalExperience: (json['totalExperience'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      currentLevelProgressExp: (json['currentLevelProgressExp'] as num?)?.toInt() ?? 0,
      nextLevelRequiredExp: (json['nextLevelRequiredExp'] as num?)?.toInt() ?? 0,
      experienceToNextLevel: (json['experienceToNextLevel'] as num?)?.toInt() ?? 0,
      sourceType: json['sourceType'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gained': gained,
      'totalExperience': totalExperience,
      'level': level,
      'currentLevelProgressExp': currentLevelProgressExp,
      'nextLevelRequiredExp': nextLevelRequiredExp,
      'experienceToNextLevel': experienceToNextLevel,
      'sourceType': sourceType,
    };
  }
}
