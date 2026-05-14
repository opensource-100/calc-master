/// 关卡类型枚举
enum LevelType {
  standard,    // 标准关：准确率 + 时间
  perfection,  // 一错即败
  streak,      // 连击关
  speed,       // 速算关
  survival,    // 生存关：限时内答对 N 题
  precision,   // 精准关：错题≤N 道
  mixed,       // 混合关
}

/// 关卡配置
class LevelConfig {
  final String id;
  final int chapterId;
  final String name;
  final LevelType type;
  final int questions;
  final LevelConditions conditions;
  final Map<int, StarRule> starRules;

  LevelConfig({
    required this.id,
    required this.chapterId,
    required this.name,
    required this.type,
    required this.questions,
    required this.conditions,
    required this.starRules,
  });

  factory LevelConfig.fromJson(Map<String, dynamic> json) {
    return LevelConfig(
      id: json['id'],
      chapterId: json['chapter_id'] ?? json['chapterId'],
      name: json['name'],
      type: LevelType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => LevelType.standard,
      ),
      questions: json['questions'],
      conditions: LevelConditions.fromJson(json['conditions']),
      starRules: (json['starRules'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(int.parse(k), StarRule.fromJson(v)),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chapterId': chapterId,
      'name': name,
      'type': type.name,
      'questions': questions,
      'conditions': conditions.toJson(),
      'starRules': starRules.map((k, v) => MapEntry(k.toString(), v.toJson())),
    };
  }
}

/// 关卡条件
class LevelConditions {
  final int? minAccuracy;
  final int? maxTimeSeconds;
  final int? minStreak;
  final bool? failOnFirstWrong;
  final int? minCorrectCount;
  final int? maxWrongCount;

  LevelConditions({
    this.minAccuracy,
    this.maxTimeSeconds,
    this.minStreak,
    this.failOnFirstWrong,
    this.minCorrectCount,
    this.maxWrongCount,
  });

  factory LevelConditions.fromJson(Map<String, dynamic> json) {
    final accuracy = json['accuracy'];
    final time = json['time'];
    final streak = json['streak'];
    final correctCount = json['correctCount'];
    final wrongCount = json['wrongCount'];

    return LevelConditions(
      minAccuracy: accuracy?['min'] as int?,
      maxTimeSeconds: time?['max'] as int?,
      minStreak: streak?['min'] as int?,
      failOnFirstWrong: json['failOnFirstWrong'] as bool?,
      minCorrectCount: correctCount?['min'] as int?,
      maxWrongCount: wrongCount?['max'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (minAccuracy != null) 'accuracy': {'min': minAccuracy},
      if (maxTimeSeconds != null) 'time': {'max': maxTimeSeconds},
      if (minStreak != null) 'streak': {'min': minStreak},
      if (failOnFirstWrong != null) 'failOnFirstWrong': failOnFirstWrong,
      if (minCorrectCount != null) 'correctCount': {'min': minCorrectCount},
      if (maxWrongCount != null) 'wrongCount': {'max': maxWrongCount},
    };
  }
}

/// 星级规则
class StarRule {
  final int? accuracy;
  final int? timeSeconds;
  final int? streak;
  final int? correctCount;

  StarRule({
    this.accuracy,
    this.timeSeconds,
    this.streak,
    this.correctCount,
  });

  factory StarRule.fromJson(Map<String, dynamic> json) {
    return StarRule(
      accuracy: json['accuracy'] as int?,
      timeSeconds: json['time'] as int?,
      streak: json['streak'] as int?,
      correctCount: json['correctCount'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (accuracy != null) 'accuracy': accuracy,
      if (timeSeconds != null) 'time': timeSeconds,
      if (streak != null) 'streak': streak,
      if (correctCount != null) 'correctCount': correctCount,
    };
  }

  /// 计算结果是否满足该星级
  int calculateStars(LevelResult result) {
    if (accuracy != null && result.accuracy < accuracy!) return 0;
    if (timeSeconds != null && result.timeSeconds > timeSeconds!) return 0;
    if (streak != null && result.maxStreak < streak!) return 0;
    if (correctCount != null && result.correctCount < correctCount!) return 0;
    return 1; // 满足条件，但具体星级由引擎从 3 星往下检查
  }
}

/// 关卡结果
class LevelResult {
  final int correctCount;
  final int wrongCount;
  final int timeSeconds;
  final int maxStreak;
  final List<QuestionResult> questionResults;

  LevelResult({
    required this.correctCount,
    required this.wrongCount,
    required this.timeSeconds,
    required this.maxStreak,
    required this.questionResults,
  });

  /// accuracy 由后端计算 (correctCount / (correctCount + wrongCount))
  double get accuracy =>
      correctCount + wrongCount == 0 ? 0 : correctCount / (correctCount + wrongCount);

  factory LevelResult.fromJson(Map<String, dynamic> json) {
    return LevelResult(
      correctCount: json['correctCount'] ?? json['correct_count'],
      wrongCount: json['wrongCount'] ?? json['wrong_count'],
      timeSeconds: json['timeSeconds'] ?? json['time_seconds'],
      maxStreak: json['maxStreak'] ?? json['max_streak'],
      questionResults: (json['questionResults'] as List<dynamic>?)
              ?.map((e) => QuestionResult.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'correctCount': correctCount,
      'wrongCount': wrongCount,
      'timeSeconds': timeSeconds,
      'maxStreak': maxStreak,
      'questionResults': questionResults.map((e) => e.toJson()).toList(),
    };
  }

  int get totalQuestions => correctCount + wrongCount;
}

/// 单题结果
class QuestionResult {
  final int index;
  final String expression;
  final String correctAnswer;
  final String userAnswer;
  final bool isCorrect;
  final int timeSeconds;
  final int streak;

  QuestionResult({
    required this.index,
    required this.expression,
    required this.correctAnswer,
    required this.userAnswer,
    required this.isCorrect,
    required this.timeSeconds,
    required this.streak,
  });

  factory QuestionResult.fromJson(Map<String, dynamic> json) {
    return QuestionResult(
      index: json['index'] ?? 0,
      expression: json['expression'] ?? '',
      correctAnswer: '${json['correctAnswer'] ?? json['correct_answer'] ?? ''}',
      userAnswer: '${json['userAnswer'] ?? json['user_answer'] ?? ''}',
      isCorrect: json['isCorrect'] ?? json['is_correct'] ?? false,
      timeSeconds: json['timeSeconds'] ?? json['time_seconds'] ?? 0,
      streak: json['streak'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'index': index,
      'expression': expression,
      'correctAnswer': correctAnswer,
      'userAnswer': userAnswer,
      'isCorrect': isCorrect,
      'timeSeconds': timeSeconds,
      'streak': streak,
    };
  }
}
