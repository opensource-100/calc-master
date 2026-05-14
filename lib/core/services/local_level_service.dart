import 'dart:convert';

import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/level_config.dart';
import 'package:calc_master/core/models/level_progress.dart';
import 'package:calc_master/core/models/level_question.dart';
import 'package:calc_master/core/models/math_operation.dart';
import 'package:calc_master/core/models/question_spec.dart';
import 'package:calc_master/core/storage/local_database.dart';
import 'package:calc_master/features/practice/math_engine.dart';

/// Chapter metadata used for seeding and local queries.
class _ChapterSpec {
  final int id;
  final String name;
  final List<_LevelSpec> levels;
  final int requiredStars;

  _ChapterSpec({
    required this.id,
    required this.name,
    required this.levels,
    this.requiredStars = 15,
  });
}

class _LevelSpec {
  final String id;
  final String name;
  final LevelType type;
  final int questions;
  final LevelConditions conditions;
  final Map<int, StarRule> starRules;

  _LevelSpec({
    required this.id,
    required this.name,
    required this.type,
    required this.questions,
    required this.conditions,
    required this.starRules,
  });
}

class LocalLevelService {
  final LocalDatabase _db;
  final String _profileId;
  final MathEngine _mathEngine;

  LocalLevelService({
    required LocalDatabase db,
    required String profileId,
    required MathEngine mathEngine,
  })  : _db = db,
        _profileId = profileId,
        _mathEngine = mathEngine;

  Future<void> ensureSeeded() async {
    final db = await _db.db;
    final countResult = await db.rawQuery('SELECT COUNT(*) as cnt FROM level_configs');
    final count = (countResult.first['cnt'] as num).toInt();
    if (count > 0) return;

    final chapters = _buildDefaultChapters();
    final now = DateTime.now().toIso8601String();

    for (final chapter in chapters) {
      // Use INSERT OR IGNORE to avoid UNIQUE constraint violations on re-seed
      await db.rawInsert('''
        INSERT OR IGNORE INTO profile_chapter_progress
        (profile_id, chapter_id, total_stars, completed_levels, unlocked_at)
        VALUES (?, ?, ?, ?, ?)
      ''', [
        _profileId,
        chapter.id,
        0,
        0,
        chapter.id == 1 ? now : null,
      ]);

      for (final level in chapter.levels) {
        final starRulesJson = jsonEncode({
          for (final entry in level.starRules.entries)
            entry.key.toString(): _starRuleToJson(entry.value),
        });
        final conditionsJson = jsonEncode(_conditionsToJson(level.conditions));

        await db.rawInsert('''
          INSERT OR IGNORE INTO level_configs
          (id, chapter_id, name, type, questions, conditions_json, star_rules_json, created_at)
          VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ''', [
          level.id,
          chapter.id,
          level.name,
          level.type.name,
          level.questions,
          conditionsJson,
          starRulesJson,
          now,
        ]);
      }
    }
  }

  List<_ChapterSpec> _buildDefaultChapters() {
    return [
      _ChapterSpec(
        id: 1,
        name: '加法入门',
        requiredStars: 15,
        levels: [
          _level('1-1', '10以内加法', LevelType.standard, 10,
              minAccuracy: 60, stars: [60, 80, 95]),
          _level('1-2', '20以内加法', LevelType.standard, 10,
              minAccuracy: 60, stars: [60, 80, 95]),
          _level('1-3', '加法练习', LevelType.standard, 15,
              minAccuracy: 65, stars: [65, 80, 95]),
          _level('1-4', '快速加法', LevelType.speed, 10,
              maxTimeSeconds: 60, stars: [5, 45, 35]),
          _level('1-5', '加法挑战', LevelType.perfection, 10,
              minAccuracy: 100, stars: [100]),
        ],
      ),
      _ChapterSpec(
        id: 2,
        name: '减法入门',
        requiredStars: 15,
        levels: [
          _level('2-1', '10以内减法', LevelType.standard, 10,
              minAccuracy: 60, stars: [60, 80, 95]),
          _level('2-2', '20以内减法', LevelType.standard, 10,
              minAccuracy: 60, stars: [60, 80, 95]),
          _level('2-3', '减法练习', LevelType.standard, 15,
              minAccuracy: 65, stars: [65, 80, 95]),
          _level('2-4', '快速减法', LevelType.speed, 10,
              maxTimeSeconds: 60, stars: [5, 45, 35]),
          _level('2-5', '减法挑战', LevelType.perfection, 10,
              minAccuracy: 100, stars: [100]),
        ],
      ),
      _ChapterSpec(
        id: 3,
        name: '混合运算',
        requiredStars: 20,
        levels: [
          _level('3-1', '加减混合', LevelType.mixed, 15,
              minAccuracy: 65, stars: [65, 80, 95]),
          _level('3-2', '连加连减', LevelType.mixed, 15,
              minAccuracy: 70, stars: [70, 85, 95]),
          _level('3-3', '速算挑战', LevelType.speed, 10,
              maxTimeSeconds: 45, stars: [5, 40, 30]),
          _level('3-4', '精准训练', LevelType.precision, 15,
              maxWrongCount: 2, stars: [3, 2, 0]),
          _level('3-5', '综合测试', LevelType.mixed, 20,
              minAccuracy: 70, stars: [70, 85, 95]),
        ],
      ),
      _ChapterSpec(
        id: 4,
        name: '乘法入门',
        requiredStars: 20,
        levels: [
          _level('4-1', '乘法口诀', LevelType.standard, 10,
              minAccuracy: 60, stars: [60, 80, 95]),
          _level('4-2', '乘法练习', LevelType.standard, 15,
              minAccuracy: 65, stars: [65, 80, 95]),
          _level('4-3', '乘法挑战', LevelType.perfection, 10,
              minAccuracy: 100, stars: [100]),
          _level('4-4', '快速乘法', LevelType.speed, 10,
              maxTimeSeconds: 60, stars: [5, 45, 35]),
          _level('4-5', '乘法测试', LevelType.standard, 20,
              minAccuracy: 70, stars: [70, 85, 95]),
        ],
      ),
      _ChapterSpec(
        id: 5,
        name: '除法入门',
        requiredStars: 20,
        levels: [
          _level('5-1', '除法基础', LevelType.standard, 10,
              minAccuracy: 60, stars: [60, 80, 95]),
          _level('5-2', '除法练习', LevelType.standard, 15,
              minAccuracy: 65, stars: [65, 80, 95]),
          _level('5-3', '除法挑战', LevelType.perfection, 10,
              minAccuracy: 100, stars: [100]),
          _level('5-4', '快速除法', LevelType.speed, 10,
              maxTimeSeconds: 60, stars: [5, 45, 35]),
          _level('5-5', '除法测试', LevelType.standard, 20,
              minAccuracy: 70, stars: [70, 85, 95]),
        ],
      ),
      _ChapterSpec(
        id: 6,
        name: '综合运算',
        requiredStars: 25,
        levels: [
          _level('6-1', '四则混合', LevelType.mixed, 20,
              minAccuracy: 70, stars: [70, 85, 95]),
          _level('6-2', '高级混合', LevelType.mixed, 20,
              minAccuracy: 75, stars: [75, 85, 95]),
          _level('6-3', '极限挑战', LevelType.speed, 15,
              maxTimeSeconds: 90, stars: [5, 40, 30]),
          _level('6-4', '精准大师', LevelType.precision, 20,
              maxWrongCount: 1, stars: [2, 1, 0]),
          _level('6-5', '终极测试', LevelType.mixed, 25,
              minAccuracy: 80, stars: [80, 90, 98]),
        ],
      ),
    ];
  }

  static _LevelSpec _level(
    String id,
    String name,
    LevelType type,
    int questions, {
    int? minAccuracy,
    int? maxTimeSeconds,
    int? maxWrongCount,
    List<int>? stars,
  }) {
    return _LevelSpec(
      id: id,
      name: name,
      type: type,
      questions: questions,
      conditions: LevelConditions(
        minAccuracy: minAccuracy,
        maxTimeSeconds: maxTimeSeconds,
        maxWrongCount: maxWrongCount,
      ),
      starRules: {
        3: StarRule(
          accuracy: stars != null && stars.length > 2 ? stars[2] : null,
          timeSeconds: maxTimeSeconds != null && stars != null && stars.length > 2
              ? stars[2]
              : null,
        ),
        2: StarRule(
          accuracy: stars != null && stars.length > 1 ? stars[1] : null,
          timeSeconds: maxTimeSeconds != null && stars != null && stars.length > 1
              ? stars[1]
              : null,
        ),
        1: StarRule(
          accuracy: stars != null ? stars[0] : null,
          timeSeconds: maxTimeSeconds != null && stars != null ? stars[0] : null,
        ),
      },
    );
  }

  Map<String, dynamic> _starRuleToJson(StarRule rule) {
    return {
      if (rule.accuracy != null) 'accuracy': rule.accuracy,
      if (rule.timeSeconds != null) 'time': rule.timeSeconds,
      if (rule.streak != null) 'streak': rule.streak,
      if (rule.correctCount != null) 'correctCount': rule.correctCount,
    };
  }

  Map<String, dynamic> _conditionsToJson(LevelConditions c) {
    return {
      if (c.minAccuracy != null) 'accuracy': {'min': c.minAccuracy},
      if (c.maxTimeSeconds != null) 'time': {'max': c.maxTimeSeconds},
      if (c.minStreak != null) 'streak': {'min': c.minStreak},
      if (c.failOnFirstWrong != null) 'failOnFirstWrong': c.failOnFirstWrong,
      if (c.minCorrectCount != null) 'correctCount': {'min': c.minCorrectCount},
      if (c.maxWrongCount != null) 'wrongCount': {'max': c.maxWrongCount},
    };
  }

  Future<List<ChapterProgress>> getChapters() async {
    await ensureSeeded();
    final db = await _db.db;

    // Get chapter configs
    final chapterRows = await db.rawQuery('''
      SELECT DISTINCT chapter_id
      FROM level_configs
      ORDER BY chapter_id
    ''');

    final chapterIds = chapterRows
        .map((r) => (r['chapter_id'] as num).toInt())
        .toList();

    // Get progress for current profile
    final progressRows = await db.rawQuery('''
      SELECT chapter_id, total_stars, completed_levels, unlocked_at
      FROM profile_chapter_progress
      WHERE profile_id = ?
    ''', [_profileId]);

    final progressMap = <int, Map<String, dynamic>>{};
    for (final row in progressRows) {
      progressMap[(row['chapter_id'] as num).toInt()] = row;
    }

    final chapters = <ChapterProgress>[];
    for (var i = 0; i < chapterIds.length; i++) {
      final chapterId = chapterIds[i];
      final progress = progressMap[chapterId];
      final isUnlocked = progress != null && progress['unlocked_at'] != null;

      chapters.add(ChapterProgress(
        chapterId: chapterId,
        totalStars: progress != null
            ? (progress['total_stars'] as num?)?.toInt() ?? 0
            : 0,
        completedLevels: progress != null
            ? (progress['completed_levels'] as num?)?.toInt() ?? 0
            : 0,
        unlockedAt: progress?['unlocked_at'] != null
            ? DateTime.parse(progress!['unlocked_at'] as String)
            : null,
        isUnlocked: isUnlocked,
      ));
    }

    return chapters;
  }

  Future<ChapterWithLevels> getChapter(int chapterId) async {
    await ensureSeeded();
    final db = await _db.db;

    // Get chapter progress
    final progressRows = await db.rawQuery('''
      SELECT total_stars, completed_levels, unlocked_at
      FROM profile_chapter_progress
      WHERE profile_id = ? AND chapter_id = ?
    ''', [_profileId, chapterId]);

    final hasProgress = progressRows.isNotEmpty;
    final isUnlocked =
        hasProgress && progressRows.first['unlocked_at'] != null;

    // Get level configs for this chapter
    final levelRows = await db.rawQuery('''
      SELECT id, name, type, questions, conditions_json, star_rules_json
      FROM level_configs
      WHERE chapter_id = ?
      ORDER BY id
    ''', [chapterId]);

    final levels = <LevelConfig>[];
    for (final row in levelRows) {
      final conditionsJson = row['conditions_json'] as String?;
      final starRulesJson = row['star_rules_json'] as String?;

      final conditions = conditionsJson != null
          ? LevelConditions.fromJson(jsonDecode(conditionsJson))
          : LevelConditions();

      final starRules = starRulesJson != null
          ? _parseStarRules(jsonDecode(starRulesJson) as Map)
          : <int, StarRule>{};

      levels.add(LevelConfig(
        id: row['id'] as String,
        chapterId: chapterId,
        name: row['name'] as String,
        type: LevelType.values.firstWhere(
          (e) => e.name == (row['type'] as String),
          orElse: () => LevelType.standard,
        ),
        questions: (row['questions'] as num).toInt(),
        conditions: conditions,
        starRules: starRules,
      ));
    }

    // Get per-level progress
    final levelProgressMap = <String, int>{};
    final levelStarsMap = <String, int>{};
    final levelProgressRows = await db.rawQuery('''
      SELECT level_id, stars
      FROM profile_level_progress
      WHERE profile_id = ?
    ''', [_profileId]);

    for (final row in levelProgressRows) {
      levelProgressMap[row['level_id'] as String] = 1;
      levelStarsMap[row['level_id'] as String] =
          (row['stars'] as num?)?.toInt() ?? 0;
    }

    final chapterProgress = hasProgress
        ? ChapterProgress(
            chapterId: chapterId,
            totalStars:
                (progressRows.first['total_stars'] as num?)?.toInt() ?? 0,
            completedLevels:
                (progressRows.first['completed_levels'] as num?)?.toInt() ?? 0,
            unlockedAt: progressRows.first['unlocked_at'] != null
                ? DateTime.parse(progressRows.first['unlocked_at'] as String)
                : null,
            isUnlocked: isUnlocked,
          )
        : null;

    // Calculate total stars and required stars
    var totalStars = 0;
    for (final level in levels) {
      totalStars += levelStarsMap[level.id] ?? 0;
    }

    return ChapterWithLevels(
      chapterId: chapterId,
      name: levels.isNotEmpty ? '第${chapterId}章' : '第${chapterId}章',
      requiredStars: 15,
      isUnlocked: isUnlocked,
      totalStars: totalStars,
      completedLevels: chapterProgress?.completedLevels ?? 0,
      levels: levels,
      progress: chapterProgress,
    );
  }

  Map<int, StarRule> _parseStarRules(dynamic json) {
    if (json is! Map) return const {};
    final result = <int, StarRule>{};
    for (final entry in json.entries) {
      final key = int.tryParse(entry.key.toString());
      if (key != null && entry.value is Map) {
        result[key] = StarRule(
          accuracy: (entry.value as Map)['accuracy'] as int?,
          timeSeconds: (entry.value as Map)['time'] as int?,
          streak: (entry.value as Map)['streak'] as int?,
          correctCount: (entry.value as Map)['correctCount'] as int?,
        );
      }
    }
    return result;
  }

  Future<Map<String, dynamic>> getAllProgress() async {
    await ensureSeeded();
    final db = await _db.db;

    final levelProgressRows = await db.rawQuery('''
      SELECT level_id, stars, best_accuracy, best_time_seconds, best_streak, attempt_count
      FROM profile_level_progress
      WHERE profile_id = ?
    ''', [_profileId]);

    final levels = levelProgressRows.map((row) {
      return LevelProgress(
        levelId: row['level_id'] as String,
        stars: (row['stars'] as num?)?.toInt() ?? 0,
        bestAccuracy: (row['best_accuracy'] as num?)?.toDouble(),
        bestTimeSeconds: (row['best_time_seconds'] as num?)?.toInt(),
        bestStreak: (row['best_streak'] as num?)?.toInt(),
        attemptCount: (row['attempt_count'] as num?)?.toInt() ?? 0,
      ).toJson();
    }).toList();

    return {'levels': levels};
  }

  Future<List<LevelQuestion>> generateFreePracticeQuestions({
    required String gradeLevel,
    required List<String> operations,
    required int questionCount,
  }) async {
    final grade = GradeLevel.values.firstWhere(
      (g) => g.name == gradeLevel,
      orElse: () => GradeLevel.grade2,
    );

    final ops = operations.map((name) {
      switch (name) {
        case 'add':
          return MathOperation.add;
        case 'subtract':
          return MathOperation.subtract;
        case 'multiply':
          return MathOperation.multiply;
        case 'divide':
          return MathOperation.divide;
        default:
          return MathOperation.add;
      }
    }).toSet();

    final spec = QuestionSpec(
      gradeLevel: grade,
      operations: ops,
      questionCount: questionCount,
    );

    final mathQuestions = _mathEngine.generate(spec);
    return mathQuestions.asMap().entries.map((entry) {
      return LevelQuestion(
        index: entry.key,
        expressionText: entry.value.expression,
        operation: entry.value.operation.name,
        answerKind: 'integer',
        inputMode: 'digits',
        answerText: entry.value.answer.toString(),
      );
    }).toList();
  }

  Future<StartLevelResponse> startLevel({
    required String levelId,
    required String gradeLevel,
  }) async {
    final db = await _db.db;

    // Get level config to determine operations
    final levelRows = await db.rawQuery('''
      SELECT id, name, questions, type
      FROM level_configs
      WHERE id = ?
    ''', [levelId]);

    int questionCount = 10;
    if (levelRows.isNotEmpty) {
      questionCount = (levelRows.first['questions'] as num).toInt();
    }

    final grade = GradeLevel.values.firstWhere(
      (g) => g.name == gradeLevel,
      orElse: () => GradeLevel.grade2,
    );

    // For level mode, use all four operations
    final ops = {
      MathOperation.add,
      MathOperation.subtract,
      MathOperation.multiply,
      MathOperation.divide,
    };

    final spec = QuestionSpec(
      gradeLevel: grade,
      operations: ops,
      questionCount: questionCount,
    );

    final mathQuestions = _mathEngine.generate(spec);
    final levelQuestions = mathQuestions.asMap().entries.map((entry) {
      return LevelQuestion(
        index: entry.key,
        expressionText: entry.value.expression,
        operation: entry.value.operation.name,
        answerKind: 'integer',
        inputMode: 'digits',
        answerText: entry.value.answer.toString(),
      );
    }).toList();

    // Create session
    final sessionId = 'level-session-${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();
    final expiresAt = now.add(const Duration(hours: 1));

    await db.insert('level_sessions', {
      'id': sessionId,
      'profile_id': _profileId,
      'level_id': levelId,
      'questions_json': jsonEncode(levelQuestions.map((q) {
        return {
          'index': q.index,
          'expression': q.expressionText,
          'operation': q.operation,
          'answerKind': q.answerKind,
          'inputMode': q.inputMode,
          'answerText': q.answerText,
        };
      }).toList()),
      'created_at': now.toIso8601String(),
      'expires_at': expiresAt.toIso8601String(),
    });

    return StartLevelResponse(
      sessionId: sessionId,
      questions: levelQuestions,
    );
  }

  Future<LevelSubmissionResponse> submitLevelAnswers({
    required String levelId,
    required String sessionId,
    required List<LevelAnswer> answers,
  }) async {
    // This is handled by PracticeRepository.saveResult in the local flow.
    // This method exists for API compatibility but delegates to local save.
    throw UnsupportedError(
      'submitLevelAnswers is handled locally via PracticeRepository.saveResult',
    );
  }

  Future<LevelProgress> getLevelProgress(String levelId) async {
    final db = await _db.db;

    final rows = await db.rawQuery('''
      SELECT stars, best_accuracy, best_time_seconds, best_streak, completed_at, attempt_count
      FROM profile_level_progress
      WHERE profile_id = ? AND level_id = ?
    ''', [_profileId, levelId]);

    if (rows.isEmpty) {
      return LevelProgress(
        levelId: levelId,
        stars: 0,
        attemptCount: 0,
      );
    }

    final row = rows.first;
    return LevelProgress(
      levelId: levelId,
      stars: (row['stars'] as num?)?.toInt() ?? 0,
      bestAccuracy: (row['best_accuracy'] as num?)?.toDouble(),
      bestTimeSeconds: (row['best_time_seconds'] as num?)?.toInt(),
      bestStreak: (row['best_streak'] as num?)?.toInt(),
      completedAt: row['completed_at'] != null
          ? DateTime.parse(row['completed_at'] as String)
          : null,
      attemptCount: (row['attempt_count'] as num?)?.toInt() ?? 0,
    );
  }
}
