class UnlockedAchievement {
  const UnlockedAchievement({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    required this.unlockedAt,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String icon;
  final DateTime unlockedAt;

  factory UnlockedAchievement.fromJson(Map<String, dynamic> json) {
    return UnlockedAchievement(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      icon: json['icon'] as String,
      unlockedAt: DateTime.parse(json['unlockedAt'] as String),
    );
  }
}
