class LeaderboardSnapshot {
  const LeaderboardSnapshot({
    required this.topEntries,
    required this.currentProfile,
  });

  final List<LeaderboardEntry> topEntries;
  final LeaderboardEntry currentProfile;

  factory LeaderboardSnapshot.fromJson(Map<String, dynamic> json) {
    final topEntries =
        (json['topEntries'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(LeaderboardEntry.fromJson)
            .toList(growable: false);

    return LeaderboardSnapshot(
      topEntries: topEntries,
      currentProfile: LeaderboardEntry.fromJson(
        json['currentProfile'] as Map<String, dynamic>? ??
            const <String, dynamic>{},
      ),
    );
  }
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.rank,
    required this.profileId,
    required this.displayName,
    required this.gradeLevel,
    required this.avatarIndex,
    required this.totalExperience,
    required this.level,
    required this.isCurrentProfile,
  });

  final int rank;
  final String profileId;
  final String displayName;
  final String gradeLevel;
  final int avatarIndex;
  final int totalExperience;
  final int level;
  final bool isCurrentProfile;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      profileId: json['profileId'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      gradeLevel: json['gradeLevel'] as String? ?? 'grade1',
      avatarIndex: (json['avatarIndex'] as num?)?.toInt() ?? 0,
      totalExperience: (json['totalExperience'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      isCurrentProfile: json['isCurrentProfile'] as bool? ?? false,
    );
  }
}
