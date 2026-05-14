class WrongNotebookSnapshot {
  const WrongNotebookSnapshot({
    required this.overview,
    required this.groups,
  });

  final WrongNotebookOverview overview;
  final List<WrongNotebookGroup> groups;

  factory WrongNotebookSnapshot.fromJson(Map<String, dynamic> json) {
    return WrongNotebookSnapshot(
      overview: WrongNotebookOverview.fromJson(
        json['overview'] as Map<String, dynamic>? ?? const {},
      ),
      groups: (json['groups'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(WrongNotebookGroup.fromJson)
          .toList(growable: false),
    );
  }
}

class WrongNotebookOverview {
  const WrongNotebookOverview({
    required this.totalWrongCount,
    required this.conqueredCount,
  });

  final int totalWrongCount;
  final int conqueredCount;

  factory WrongNotebookOverview.fromJson(Map<String, dynamic> json) {
    return WrongNotebookOverview(
      totalWrongCount: (json['totalWrongCount'] as num?)?.toInt() ?? 0,
      conqueredCount: (json['conqueredCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class WrongNotebookGroup {
  const WrongNotebookGroup({
    required this.title,
    required this.items,
  });

  final String title;
  final List<WrongNotebookItem> items;

  factory WrongNotebookGroup.fromJson(Map<String, dynamic> json) {
    return WrongNotebookGroup(
      title: json['title'] as String? ?? '',
      items: (json['items'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(WrongNotebookItem.fromJson)
          .toList(growable: false),
    );
  }
}

class WrongNotebookItem {
  const WrongNotebookItem({
    required this.expression,
    required this.wrongAnswer,
    required this.correctAnswer,
    required this.wrongCount,
  });

  final String expression;
  final String wrongAnswer;
  final String correctAnswer;
  final int wrongCount;

  factory WrongNotebookItem.fromJson(Map<String, dynamic> json) {
    return WrongNotebookItem(
      expression: json['expression'] as String? ?? '',
      wrongAnswer: json['wrongAnswer'] as String? ?? '',
      correctAnswer: json['correctAnswer'] as String? ?? '',
      wrongCount: (json['wrongCount'] as num?)?.toInt() ?? 0,
    );
  }
}
