import 'dart:math';

import 'package:calc_master/core/models/growth_report.dart';
import 'package:calc_master/core/storage/local_database.dart';
import 'package:sqflite/sqflite.dart';

class LocalGrowthReportService {
  final LocalDatabase _db;
  final String _profileId;

  LocalGrowthReportService({
    required LocalDatabase db,
    required String profileId,
  })  : _db = db,
        _profileId = profileId;

  Future<GrowthReport> getReport() async {
    final db = await _db.db;

    final overview = await _computeOverview(db);
    final trends = await _computeTrends(db);
    final structure = await _computeStructure(db);
    final diagnosis = await _computeDiagnosis(db);

    return GrowthReport(
      overview: overview,
      trends: trends,
      structure: structure,
      diagnosis: diagnosis,
    );
  }

  Future<GrowthOverview> _computeOverview(Database db) async {
    // Total learning days: distinct dates from practice_sessions
    final learningDaysRows = await db.rawQuery('''
      SELECT COUNT(DISTINCT DATE(completed_at)) as days
      FROM practice_sessions
      WHERE profile_id = ? AND completed_at IS NOT NULL
    ''', [_profileId]);
    final totalLearningDays =
        (learningDaysRows.first['days'] as num?)?.toInt() ?? 0;

    // Current check-in streak
    final streakRows = await db.rawQuery('''
      SELECT current_streak_days FROM profile_stats WHERE profile_id = ?
    ''', [_profileId]);
    final currentCheckinStreak =
        (streakRows.first['current_streak_days'] as num?)?.toInt() ?? 0;

    // Total questions
    final questionsRows = await db.rawQuery('''
      SELECT total_questions FROM profile_stats WHERE profile_id = ?
    ''', [_profileId]);
    final totalQuestions =
        (questionsRows.first['total_questions'] as num?)?.toInt() ?? 0;

    // Total experience
    final expRows = await db.rawQuery('''
      SELECT total_experience FROM profile_experience WHERE profile_id = ?
    ''', [_profileId]);
    final totalExperience =
        (expRows.first['total_experience'] as num?)?.toInt() ?? 0;

    return GrowthOverview(
      totalLearningDays: totalLearningDays,
      currentCheckinStreak: currentCheckinStreak,
      totalQuestions: totalQuestions,
      totalExperience: totalExperience,
    );
  }

  Future<GrowthTrends> _computeTrends(Database db) async {
    // Last 30 days practice counts by date
    final practiceRows = await db.rawQuery('''
      SELECT DATE(completed_at) as day,
             COUNT(*) as count,
             AVG(CASE WHEN attempt_details_json IS NOT NULL
               THEN (
                 SELECT CAST(COUNT(*) AS REAL) * 100 /
                   (SELECT COUNT(*) FROM json_each(attempt_details_json))
                 FROM json_each(attempt_details_json)
                 WHERE json_extract(value, '\$.isCorrect') = 1
               )
               ELSE accuracy * 100
             END) as avg_accuracy,
             AVG(average_seconds) as avg_speed
      FROM practice_sessions
      WHERE profile_id = ? AND completed_at IS NOT NULL
        AND completed_at >= datetime('now', '-30 days')
      GROUP BY day
      ORDER BY day ASC
    ''', [_profileId]);

    final last30DaysPracticeCounts = <int>[];
    final accuracyTrend = <double>[];
    final speedTrend = <double>[];

    for (final row in practiceRows) {
      last30DaysPracticeCounts.add((row['count'] as num).toInt());
      accuracyTrend.add((row['avg_accuracy'] as num?)?.toDouble() ?? 0);
      speedTrend.add((row['avg_speed'] as num?)?.toDouble() ?? 0);
    }

    // Pad to 30 days with zeros if needed
    while (last30DaysPracticeCounts.length < 30) {
      last30DaysPracticeCounts.insert(0, 0);
      accuracyTrend.insert(0, 0);
      speedTrend.insert(0, 0);
    }

    // Practice count change percent (compare last 15 days vs previous 15 days)
    var practiceCountChangePercent = 0;
    if (last30DaysPracticeCounts.isNotEmpty) {
      final mid = last30DaysPracticeCounts.length ~/ 2;
      final firstHalf = last30DaysPracticeCounts.sublist(0, mid).fold<int>(
          0, (sum, v) => sum + v);
      final secondHalf = last30DaysPracticeCounts.sublist(mid).fold<int>(
          0, (sum, v) => sum + v);
      if (firstHalf > 0) {
        practiceCountChangePercent =
            ((secondHalf - firstHalf) * 100 / firstHalf).round();
      } else if (secondHalf > 0) {
        practiceCountChangePercent = 100;
      }
    }

    return GrowthTrends(
      last30DaysPracticeCounts: last30DaysPracticeCounts,
      accuracyTrend: accuracyTrend,
      speedTrend: speedTrend,
      practiceCountChangePercent: practiceCountChangePercent,
    );
  }

  Future<GrowthStructure> _computeStructure(Database db) async {
    // Mode distribution: count sessions by mode
    final modeRows = await db.rawQuery('''
      SELECT mode, COUNT(*) as count
      FROM practice_sessions
      WHERE profile_id = ?
      GROUP BY mode
    ''', [_profileId]);

    var levelCount = 0;
    var freeCount = 0;
    var endlessCount = 0;

    for (final row in modeRows) {
      final mode = row['mode'] as String;
      final count = (row['count'] as num).toInt();
      switch (mode) {
        case 'level':
          levelCount = count;
        case 'free':
          freeCount = count;
        case 'endless':
          endlessCount = count;
      }
    }

    final totalModeCount = levelCount + freeCount + endlessCount;
    int modePercent(int count) =>
        totalModeCount == 0 ? 0 : (count * 100 ~/ totalModeCount);

    // Total stars and target
    final starsRows = await db.rawQuery('''
      SELECT COALESCE(SUM(stars), 0) as total_stars
      FROM profile_level_progress
      WHERE profile_id = ?
    ''', [_profileId]);
    final totalStars =
        (starsRows.first['total_stars'] as num?)?.toInt() ?? 0;

    final levelCountRows = await db.rawQuery('''
      SELECT COUNT(*) as cnt FROM level_configs
    ''');
    final totalLevelCount =
        (levelCountRows.first['cnt'] as num?)?.toInt() ?? 0;
    final totalStarTarget = totalLevelCount * 3;

    // Level progress percent
    final levelProgressRows = await db.rawQuery('''
      SELECT COUNT(*) as completed FROM profile_level_progress
      WHERE profile_id = ? AND stars > 0
    ''', [_profileId]);
    final completedLevels =
        (levelProgressRows.first['completed'] as num?)?.toInt() ?? 0;
    final levelProgressPercent =
        totalLevelCount == 0 ? 0 : (completedLevels * 100 / totalLevelCount);

    return GrowthStructure(
      modeDistribution: GrowthModeDistribution(
        level: modePercent(levelCount),
        free: modePercent(freeCount),
        endless: modePercent(endlessCount),
      ),
      levelProgressPercent: levelProgressPercent.clamp(0, 100).toInt(),
      totalStars: totalStars,
      totalStarTarget: totalStarTarget,
    );
  }

  Future<GrowthDiagnosis> _computeDiagnosis(Database db) async {
    // Top wrong questions
    final wrongRows = await db.rawQuery('''
      SELECT expression, COUNT(*) as wrong_count
      FROM wrong_questions
      WHERE profile_id = ?
      GROUP BY expression
      ORDER BY wrong_count DESC
      LIMIT 10
    ''', [_profileId]);

    final topWrongQuestions = wrongRows
        .map((row) => GrowthWrongQuestion(
              expression: row['expression'] as String,
              wrongCount: (row['wrong_count'] as num).toInt(),
            ))
        .toList();

    // Weak points: determine from operation mistake patterns
    final weakPoints = <String>[];
    final opMistakeRows = await db.rawQuery('''
      SELECT mode, COUNT(*) as cnt
      FROM wrong_questions wq
      JOIN practice_sessions ps ON ps.id = wq.practice_session_id
      WHERE wq.profile_id = ?
      GROUP BY ps.mode
      ORDER BY cnt DESC
    ''', [_profileId]);

    if (opMistakeRows.isNotEmpty) {
      final topMode = opMistakeRows.first['mode'] as String;
      switch (topMode) {
        case 'level':
          weakPoints.add('闯关模式需要加强练习');
        case 'free':
          weakPoints.add('基础运算需要巩固');
        case 'endless':
          weakPoints.add('耐力练习可以提升');
      }
    }

    // Determine operation weaknesses from wrong question expressions
    if (wrongRows.isNotEmpty) {
      final addWrongs = wrongRows
          .where((r) => (r['expression'] as String).contains('+'))
          .length;
      final subWrongs = wrongRows
          .where((r) => (r['expression'] as String).contains('-'))
          .length;
      final mulWrongs = wrongRows
          .where((r) => (r['expression'] as String).contains('×'))
          .length;
      final divWrongs = wrongRows
          .where((r) => (r['expression'] as String).contains('÷'))
          .length;

      final maxWrong = max(max(addWrongs, subWrongs), max(mulWrongs, divWrongs));
      if (maxWrong > 2) {
        if (mulWrongs == maxWrong) weakPoints.add('乘法');
        if (divWrongs == maxWrong) weakPoints.add('除法');
        if (addWrongs == maxWrong && addWrongs > mulWrongs) weakPoints.add('加法进位');
        if (subWrongs == maxWrong && subWrongs > mulWrongs) weakPoints.add('减法借位');
      }
    }

    if (weakPoints.isEmpty) {
      weakPoints.add('继续练习保持状态');
    }

    final nextActions = [
      '针对薄弱点进行专项练习',
      '每天保持15分钟练习',
    ];

    return GrowthDiagnosis(
      topWrongQuestions: topWrongQuestions,
      weakPoints: weakPoints,
      nextActions: nextActions,
    );
  }
}
