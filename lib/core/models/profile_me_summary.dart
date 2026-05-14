import 'package:calc_master/core/models/achievement.dart';

class ProfileMeSummary {
  const ProfileMeSummary({
    required this.practiceDays,
    required this.totalExperience,
    required this.level,
    required this.levelLabel,
    required this.achievements,
    this.endlessBestCompletedCount,
  });

  final int practiceDays;
  final int totalExperience;
  final int level;
  final String levelLabel;
  final List<ProfileAchievement> achievements;
  final int? endlessBestCompletedCount;

  factory ProfileMeSummary.fromJson(Map<String, dynamic> json) {
    return ProfileMeSummary(
      practiceDays: (json['practiceDays'] as num?)?.toInt() ?? 0,
      totalExperience: (json['totalExperience'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      levelLabel: json['levelLabel'] as String? ?? '新手',
      endlessBestCompletedCount:
          (json['endlessBestCompletedCount'] as num?)?.toInt(),
      achievements: (json['achievements'] as List<dynamic>? ?? const <dynamic>[])
          .cast<Map<String, dynamic>>()
          .map(ProfileAchievement.fromJson)
          .toList(growable: false),
    );
  }
}
