class AchievementWallResponse {
  const AchievementWallResponse({
    required this.pageTitle,
    required this.pageSubtitle,
    required this.sections,
  });

  final String pageTitle;
  final String pageSubtitle;
  final List<AchievementWallSection> sections;

  factory AchievementWallResponse.fromJson(Map<String, dynamic> json) {
    return AchievementWallResponse(
      pageTitle: json['pageTitle'] as String? ?? '成就勋章',
      pageSubtitle: json['pageSubtitle'] as String? ?? '',
      sections: (json['sections'] as List<dynamic>? ?? const <dynamic>[])
          .cast<Map<String, dynamic>>()
          .map(AchievementWallSection.fromJson)
          .toList(growable: false),
    );
  }
}

class AchievementWallSection {
  const AchievementWallSection({
    required this.id,
    required this.title,
    required this.order,
    required this.majorCard,
    required this.items,
  });

  final String id;
  final String title;
  final int order;
  final AchievementWallMajorCard majorCard;
  final List<AchievementWallItem> items;

  factory AchievementWallSection.fromJson(Map<String, dynamic> json) {
    return AchievementWallSection(
      id: json['id'] as String,
      title: json['title'] as String,
      order: json['order'] as int? ?? 0,
      majorCard: AchievementWallMajorCard.fromJson(
        json['majorCard'] as Map<String, dynamic>,
      ),
      items: (json['items'] as List<dynamic>? ?? const <dynamic>[])
          .cast<Map<String, dynamic>>()
          .map(AchievementWallItem.fromJson)
          .toList(growable: false),
    );
  }

  int get unlockedCount => items.where((item) => item.isUnlocked).length;
}

class AchievementWallMajorCard {
  const AchievementWallMajorCard({
    required this.achievementId,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.rewardText,
    required this.status,
    required this.statusText,
    required this.tone,
    required this.layout,
    required this.progressValue,
    required this.progressMeta,
  });

  final String achievementId;
  final String name;
  final String subtitle;
  final String icon;
  final String rewardText;
  final String status;
  final String statusText;
  final String tone;
  final String layout;
  final double? progressValue;
  final AchievementWallProgressMeta? progressMeta;

  factory AchievementWallMajorCard.fromJson(Map<String, dynamic> json) {
    return AchievementWallMajorCard(
      achievementId: json['achievementId'] as String,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      icon: json['icon'] as String? ?? 'workspace_premium',
      rewardText: json['rewardText'] as String? ?? '',
      status: json['status'] as String? ?? 'locked',
      statusText: json['statusText'] as String? ?? '',
      tone: json['tone'] as String? ?? 'locked',
      layout: json['layout'] as String? ?? 'reward',
      progressValue: (json['progressValue'] as num?)?.toDouble(),
      progressMeta: json['progressMeta'] == null
          ? null
          : AchievementWallProgressMeta.fromJson(
              json['progressMeta'] as Map<String, dynamic>,
            ),
    );
  }

  bool get isUnlocked => status == 'unlocked';
}

class AchievementWallProgressMeta {
  const AchievementWallProgressMeta({
    required this.current,
    required this.target,
  });

  final int? current;
  final int? target;

  factory AchievementWallProgressMeta.fromJson(Map<String, dynamic> json) {
    return AchievementWallProgressMeta(
      current: json['current'] as int?,
      target: json['target'] as int?,
    );
  }
}

class AchievementWallItem {
  const AchievementWallItem({
    required this.achievementId,
    required this.name,
    required this.icon,
    required this.status,
    required this.statusText,
    required this.isUnlocked,
    required this.tone,
  });

  final String achievementId;
  final String name;
  final String icon;
  final String status;
  final String statusText;
  final bool isUnlocked;
  final String tone;

  factory AchievementWallItem.fromJson(Map<String, dynamic> json) {
    return AchievementWallItem(
      achievementId: json['achievementId'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? 'workspace_premium',
      status: json['status'] as String? ?? 'locked',
      statusText: json['statusText'] as String? ?? '',
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      tone: json['tone'] as String? ?? 'locked',
    );
  }
}
