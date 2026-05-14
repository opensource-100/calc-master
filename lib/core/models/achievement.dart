/// 成就奖励类型
enum RewardType {
  badge,      // 荣誉徽章
  title,      // 可装备称号
  unlock,     // 功能解锁
  currency,   // 虚拟货币
  item,       // 消耗品
  bonus,      // 特殊奖励
}

/// 成就奖励
class AchievementReward {
  final RewardType type;
  final dynamic value;
  final String display;

  AchievementReward({
    required this.type,
    required this.value,
    required this.display,
  });

  factory AchievementReward.fromJson(Map<String, dynamic> json) {
    return AchievementReward(
      type: RewardType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => RewardType.badge,
      ),
      value: json['value'],
      display: json['display'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'value': value,
      'display': display,
    };
  }
}

/// 成就配置
class AchievementConfig {
  final String id;
  final String category;
  final String name;
  final String description;
  final String icon;
  final String trigger;
  final List<Condition> conditions;
  final List<AchievementReward> rewards;

  AchievementConfig({
    required this.id,
    required this.category,
    required this.name,
    required this.description,
    required this.icon,
    required this.trigger,
    required this.conditions,
    required this.rewards,
  });

  factory AchievementConfig.fromJson(Map<String, dynamic> json) {
    return AchievementConfig(
      id: json['id'],
      category: json['category'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      trigger: json['trigger'],
      conditions: (json['conditions'] as List<dynamic>)
          .map((e) => Condition.fromJson(e))
          .toList(),
      rewards: (json['rewards'] as List<dynamic>)
          .map((e) => AchievementReward.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'name': name,
      'description': description,
      'icon': icon,
      'trigger': trigger,
      'conditions': conditions.map((e) => e.toJson()).toList(),
      'rewards': rewards.map((e) => e.toJson()).toList(),
    };
  }
}

/// 成就条件
class Condition {
  final String field;
  final String operator;
  final dynamic value;

  Condition({
    required this.field,
    required this.operator,
    required this.value,
  });

  factory Condition.fromJson(Map<String, dynamic> json) {
    return Condition(
      field: json['field'],
      operator: json['operator'],
      value: json['value'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'field': field,
      'operator': operator,
      'value': value,
    };
  }
}

/// 成就分类
class AchievementCategory {
  final String id;
  final List<AchievementConfig> achievements;

  AchievementCategory({
    required this.id,
    required this.achievements,
  });

  factory AchievementCategory.fromJson(Map<String, dynamic> json) {
    return AchievementCategory(
      id: json['id'],
      achievements: (json['achievements'] as List<dynamic>)
          .map((e) => AchievementConfig.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'achievements': achievements.map((e) => e.toJson()).toList(),
    };
  }
}

/// 用户成就
class ProfileAchievement {
  final String id;
  final String profileId;
  final String achievementId;
  final DateTime unlockedAt;
  final Map<String, dynamic>? contextSnapshot;

  // 关联的配置信息
  final String? name;
  final String? description;
  final String? icon;
  final String? category;
  final List<AchievementReward>? rewards;

  ProfileAchievement({
    required this.id,
    required this.profileId,
    required this.achievementId,
    required this.unlockedAt,
    this.contextSnapshot,
    this.name,
    this.description,
    this.icon,
    this.category,
    this.rewards,
  });

  factory ProfileAchievement.fromJson(Map<String, dynamic> json) {
    return ProfileAchievement(
      id: json['id'],
      profileId: json['profileId'] ?? json['profile_id'],
      achievementId: json['achievementId'] ?? json['achievement_id'],
      unlockedAt: DateTime.parse(json['unlockedAt'] ?? json['unlocked_at']),
      contextSnapshot: json['contextSnapshot'] ?? json['context_snapshot'],
      name: json['name'],
      description: json['description'],
      icon: json['icon'],
      category: json['category'],
      rewards: (json['rewards'] as List<dynamic>?)
          ?.map((e) => AchievementReward.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profileId': profileId,
      'achievementId': achievementId,
      'unlockedAt': unlockedAt.toIso8601String(),
      'contextSnapshot': contextSnapshot,
      'name': name,
      'description': description,
      'icon': icon,
      'category': category,
      'rewards': rewards?.map((e) => e.toJson()).toList(),
    };
  }

  /// 是否已解锁
  bool get isUnlocked => true;
}
