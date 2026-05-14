class GrowthReport {
  const GrowthReport({
    required this.overview,
    required this.trends,
    required this.structure,
    required this.diagnosis,
  });

  final GrowthOverview overview;
  final GrowthTrends trends;
  final GrowthStructure structure;
  final GrowthDiagnosis diagnosis;

  factory GrowthReport.fromJson(Map<String, dynamic> json) {
    return GrowthReport(
      overview: GrowthOverview.fromJson(
        json['overview'] as Map<String, dynamic>? ?? const {},
      ),
      trends: GrowthTrends.fromJson(
        json['trends'] as Map<String, dynamic>? ?? const {},
      ),
      structure: GrowthStructure.fromJson(
        json['structure'] as Map<String, dynamic>? ?? const {},
      ),
      diagnosis: GrowthDiagnosis.fromJson(
        json['diagnosis'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

class GrowthOverview {
  const GrowthOverview({
    required this.totalLearningDays,
    required this.currentCheckinStreak,
    required this.totalQuestions,
    required this.totalExperience,
  });

  final int totalLearningDays;
  final int currentCheckinStreak;
  final int totalQuestions;
  final int totalExperience;

  factory GrowthOverview.fromJson(Map<String, dynamic> json) {
    return GrowthOverview(
      totalLearningDays: (json['totalLearningDays'] as num?)?.toInt() ?? 0,
      currentCheckinStreak:
          (json['currentCheckinStreak'] as num?)?.toInt() ?? 0,
      totalQuestions: (json['totalQuestions'] as num?)?.toInt() ?? 0,
      totalExperience: (json['totalExperience'] as num?)?.toInt() ?? 0,
    );
  }
}

class GrowthTrends {
  const GrowthTrends({
    required this.last30DaysPracticeCounts,
    required this.accuracyTrend,
    required this.speedTrend,
    required this.practiceCountChangePercent,
  });

  final List<int> last30DaysPracticeCounts;
  final List<double> accuracyTrend;
  final List<double> speedTrend;
  final int practiceCountChangePercent;

  factory GrowthTrends.fromJson(Map<String, dynamic> json) {
    return GrowthTrends(
      last30DaysPracticeCounts:
          (json['last30DaysPracticeCounts'] as List<dynamic>? ?? const [])
              .map((item) => (item as num).toInt())
              .toList(growable: false),
      accuracyTrend: (json['accuracyTrend'] as List<dynamic>? ?? const [])
          .map((item) => (item as num).toDouble())
          .toList(growable: false),
      speedTrend: (json['speedTrend'] as List<dynamic>? ?? const [])
          .map((item) => (item as num).toDouble())
          .toList(growable: false),
      practiceCountChangePercent:
          (json['practiceCountChangePercent'] as num?)?.toInt() ?? 0,
    );
  }
}

class GrowthStructure {
  const GrowthStructure({
    required this.modeDistribution,
    required this.levelProgressPercent,
    required this.totalStars,
    required this.totalStarTarget,
  });

  final GrowthModeDistribution modeDistribution;
  final int levelProgressPercent;
  final int totalStars;
  final int totalStarTarget;

  factory GrowthStructure.fromJson(Map<String, dynamic> json) {
    return GrowthStructure(
      modeDistribution: GrowthModeDistribution.fromJson(
        json['modeDistribution'] as Map<String, dynamic>? ?? const {},
      ),
      levelProgressPercent:
          (json['levelProgressPercent'] as num?)?.toInt() ?? 0,
      totalStars: (json['totalStars'] as num?)?.toInt() ?? 0,
      totalStarTarget: (json['totalStarTarget'] as num?)?.toInt() ?? 0,
    );
  }
}

class GrowthModeDistribution {
  const GrowthModeDistribution({
    required this.level,
    required this.free,
    required this.endless,
  });

  final int level;
  final int free;
  final int endless;

  factory GrowthModeDistribution.fromJson(Map<String, dynamic> json) {
    return GrowthModeDistribution(
      level: (json['level'] as num?)?.toInt() ?? 0,
      free: (json['free'] as num?)?.toInt() ?? 0,
      endless: (json['endless'] as num?)?.toInt() ?? 0,
    );
  }
}

class GrowthDiagnosis {
  const GrowthDiagnosis({
    required this.topWrongQuestions,
    required this.weakPoints,
    required this.nextActions,
  });

  final List<GrowthWrongQuestion> topWrongQuestions;
  final List<String> weakPoints;
  final List<String> nextActions;

  factory GrowthDiagnosis.fromJson(Map<String, dynamic> json) {
    return GrowthDiagnosis(
      topWrongQuestions:
          (json['topWrongQuestions'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(GrowthWrongQuestion.fromJson)
              .toList(growable: false),
      weakPoints: (json['weakPoints'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(growable: false),
      nextActions: (json['nextActions'] as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(growable: false),
    );
  }
}

class GrowthWrongQuestion {
  const GrowthWrongQuestion({
    required this.expression,
    required this.wrongCount,
  });

  final String expression;
  final int wrongCount;

  factory GrowthWrongQuestion.fromJson(Map<String, dynamic> json) {
    return GrowthWrongQuestion(
      expression: json['expression'] as String? ?? '',
      wrongCount: (json['wrongCount'] as num?)?.toInt() ?? 0,
    );
  }
}
