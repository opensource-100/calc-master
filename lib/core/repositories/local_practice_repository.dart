import 'dart:convert';
import 'dart:math';

import 'package:calc_master/core/models/experience_summary.dart';
import 'package:calc_master/core/models/math_operation.dart';
import 'package:calc_master/core/models/practice_mode.dart';
import 'package:calc_master/core/models/practice_result.dart';
import 'package:calc_master/core/models/unlocked_achievement.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/core/services/achievement_service.dart';
import 'package:calc_master/core/services/checkin_service.dart';
import 'package:calc_master/core/services/experience_service.dart' as exp;
import 'package:calc_master/core/services/wrong_question_service.dart';
import 'package:calc_master/core/storage/local_database.dart';
import 'package:sqflite/sqflite.dart';

/// Local implementation of PracticeRepository.
class LocalPracticeRepository implements PracticeRepository {
  final LocalDatabase _db;
  final AchievementService _achievementService;
  final CheckInService _checkInService;
  final WrongQuestionService _wrongQuestionService;

  LocalPracticeRepository({
    required LocalDatabase db,
    required AchievementService achievementService,
    required CheckInService checkInService,
    required WrongQuestionService wrongQuestionService,
  })  : _db = db,
        _achievementService = achievementService,
        _checkInService = checkInService,
        _wrongQuestionService = wrongQuestionService;

  Future<int> _getTotalExperience(String profileId) async {
    final db = await _db.db;
    final rows = await db.query(
      'profile_experience',
      columns: ['total_experience'],
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );
    return rows.isNotEmpty ? rows.first['total_experience'] as int : 0;
  }

  int _computeMaxStreak(List<Map<String, dynamic>>? attempts) {
    if (attempts == null || attempts.isEmpty) return 0;
    var maxStreak = 0;
    var currentStreak = 0;
    for (final attempt in attempts) {
      if (attempt['isCorrect'] == true) {
        currentStreak++;
        maxStreak = max(maxStreak, currentStreak);
      } else {
        currentStreak = 0;
      }
    }
    return maxStreak;
  }

  @override
  Future<List<PracticeResult>> loadHistory(String profileId) async {
    final db = await _db.db;
    final rows = await db.query(
      'practice_sessions',
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'completed_at DESC',
      limit: 100,
    );

    final sessionIds = rows.map((r) => r['id'] as String).toList();
    Map<String, int?> experienceMap = {};

    if (sessionIds.isNotEmpty) {
      final ledgers = await db.query(
        'experience_ledger',
        columns: ['source_id', 'experience_delta'],
        where: 'profile_id = ? AND source_type LIKE ?',
        whereArgs: [profileId, 'practice_%'],
      );
      experienceMap = {
        for (final entry in ledgers)
          entry['source_id'] as String: entry['experience_delta'] as int,
      };
    }

    return rows.map((row) {
      final modeStr = row['mode'] as String;
      return PracticeResult(
        id: row['id'] as String,
        mode: _parseMode(modeStr),
        totalCount: row['total_count'] as int,
        correctCount: row['correct_count'] as int,
        averageElapsedMs:
            ((row['average_seconds'] as num).toDouble() * 1000).round(),
        totalElapsedMs: ((row['average_seconds'] as num).toDouble() *
                (row['total_count'] as int) *
                1000)
            .round(),
        operationMistakes: const <MathOperation, int>{},
        gainedExperience: experienceMap[row['id']],
        title: row['title'] as String?,
        subtitle: row['subtitle'] as String?,
        stars: row['stars'] as int?,
        completedAt: row['completed_at'] != null
            ? DateTime.parse(row['completed_at'] as String)
            : null,
      );
    }).toList();
  }

  @override
  Future<PracticeResult?> loadResultDetail(
    String profileId,
    String resultId,
  ) async {
    final db = await _db.db;
    final rows = await db.query(
      'practice_sessions',
      where: 'id = ? AND profile_id = ?',
      whereArgs: [resultId, profileId],
    );

    if (rows.isEmpty) return null;
    final row = rows.first;

    final ledgers = await db.query(
      'experience_ledger',
      columns: ['experience_delta'],
      where: 'profile_id = ? AND source_id = ? AND source_type LIKE ?',
      whereArgs: [profileId, row['id'], 'practice_%'],
    );

    final modeStr = row['mode'] as String;
    return PracticeResult(
      id: row['id'] as String,
      mode: _parseMode(modeStr),
      totalCount: row['total_count'] as int,
      correctCount: row['correct_count'] as int,
      averageElapsedMs:
          ((row['average_seconds'] as num).toDouble() * 1000).round(),
      totalElapsedMs: ((row['average_seconds'] as num).toDouble() *
              (row['total_count'] as int) *
              1000)
          .round(),
      operationMistakes: const <MathOperation, int>{},
      gainedExperience:
          ledgers.isNotEmpty ? ledgers.first['experience_delta'] as int : null,
      title: row['title'] as String?,
      subtitle: row['subtitle'] as String?,
      stars: row['stars'] as int?,
      completedAt: row['completed_at'] != null
          ? DateTime.parse(row['completed_at'] as String)
          : null,
    );
  }

  @override
  Future<PracticeSaveResponse> saveResult(
    String profileId,
    PracticeResult result,
  ) async {
    final db = await _db.db;
    final now = DateTime.now().toIso8601String();
    final completedAt = result.completedAt?.toIso8601String() ?? now;
    final sessionId =
        result.id ?? 'session-${DateTime.now().millisecondsSinceEpoch}';

    final maxStreak = _computeMaxStreak(result.attemptDetails);

    // Get previous best score for the mode
    final previousBest = await db.query(
      'practice_sessions',
      columns: ['score'],
      where: 'profile_id = ? AND mode = ?',
      whereArgs: [profileId, result.mode.name],
      orderBy: 'score DESC',
      limit: 1,
    );
    final previousBestScore =
        previousBest.isNotEmpty ? previousBest.first['score'] as int : null;

    // Create practice session
    await db.insert('practice_sessions', {
      'id': sessionId,
      'profile_id': profileId,
      'mode': result.mode.name,
      'title': result.title,
      'subtitle': result.subtitle,
      'stars': result.stars,
      'attempt_details_json': result.attemptDetails != null
          ? jsonEncode(result.attemptDetails)
          : null,
      'score': result.score,
      'accuracy': result.accuracy,
      'average_seconds': result.averageElapsedMs / 1000,
      'total_count': result.totalCount,
      'correct_count': result.correctCount,
      'completed_at': completedAt,
    });

    // Record wrong questions
    if (result.attemptDetails != null && result.attemptDetails!.isNotEmpty) {
      await _wrongQuestionService.recordWrongQuestions(
        profileId: profileId,
        practiceSessionId: sessionId,
        mode: result.mode.name,
        completedAt: completedAt,
        attemptDetails: result.attemptDetails!,
      );
    }

    // Ensure profile stats exists
    final existingStats = await db.query(
      'profile_stats',
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );
    if (existingStats.isEmpty) {
      await db.insert('profile_stats', {
        'profile_id': profileId,
        'total_questions': 0,
        'total_levels_completed': 0,
        'total_play_time_seconds': 0,
        'current_streak_days': 0,
        'longest_streak_days': 0,
        'updated_at': now,
      });
    }
    await db.rawUpdate(
      'UPDATE profile_stats SET total_questions = total_questions + ?, updated_at = ? WHERE profile_id = ?',
      [result.totalCount, now, profileId],
    );

    // Update achievement snapshot
    final snapshot = await db.query(
      'achievement_snapshots',
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'updated_at DESC',
      limit: 1,
    );
    if (snapshot.isNotEmpty) {
      await db.rawUpdate(
        'UPDATE achievement_snapshots SET total_solved = total_solved + ?, updated_at = ? WHERE id = ?',
        [result.totalCount, completedAt, snapshot.first['id']],
      );
    } else {
      await db.insert('achievement_snapshots', {
        'id': '$profileId-achievement',
        'profile_id': profileId,
        'total_solved': result.totalCount,
        'best_streak': 0,
        'latest_achievement': '开始第一天练习',
        'updated_at': completedAt,
      });
    }

    // Award experience
    final gained = exp.computePracticeExperience(
      mode: result.mode.name,
      correctCount: result.correctCount,
      totalCount: result.totalCount,
      accuracy: result.accuracy,
      stars: result.stars,
      maxStreak: maxStreak,
      score: result.score,
    );

    // Upsert profile experience
    final existingExp = await db.query(
      'profile_experience',
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );
    if (existingExp.isEmpty) {
      await db.insert('profile_experience', {
        'profile_id': profileId,
        'total_experience': gained,
        'updated_at': now,
      });
    } else {
      await db.rawUpdate(
        'UPDATE profile_experience SET total_experience = total_experience + ?, updated_at = ? WHERE profile_id = ?',
        [gained, now, profileId],
      );
    }

    // Record experience ledger
    await db.insert(
      'experience_ledger',
      {
        'id': 'ledger-${DateTime.now().millisecondsSinceEpoch}',
        'profile_id': profileId,
        'source_type': 'practice_${result.mode.name}',
        'source_id': sessionId,
        'experience_delta': gained,
        'context_json': jsonEncode({
          'mode': result.mode.name,
          'correctCount': result.correctCount,
          'totalCount': result.totalCount,
          'accuracy': result.accuracy,
          'stars': result.stars,
          'maxStreak': maxStreak,
          'score': result.score,
        }),
        'created_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    // Check achievements
    final rawAchievements = await _achievementService.checkTrigger(
      profileId: profileId,
      eventType: 'practice_completed',
      eventData: {
        'mode': result.mode.name,
        'accuracyPercent': result.accuracy * 100,
        'totalCount': result.totalCount,
        'correctCount': result.correctCount,
        'averageSeconds': result.averageElapsedMs / 1000,
        'maxStreak': maxStreak,
        'isPerfect':
            result.correctCount == result.totalCount && result.totalCount >= 15,
        'isNewRecord':
            previousBestScore != null && result.score > previousBestScore,
        'completedAt': completedAt,
      },
    );

    final unlockedAchievements = rawAchievements
        .map((a) => UnlockedAchievement(
              id: a['id'] as String,
              name: a['name'] as String,
              description: a['description'] as String,
              category: a['category'] as String,
              icon: a['icon'] as String,
              unlockedAt: DateTime.parse(a['unlockedAt'] as String),
            ))
        .toList();

    // Complete check-in
    await _checkInService.completePractice(profileId);

    // Get updated experience overview
    final totalExp = await _getTotalExperience(profileId);
    final expOverview = exp.computeLevelFromTotalExperience(totalExp);

    return PracticeSaveResponse(
      unlockedAchievements: unlockedAchievements,
      experience: ExperienceSummary(
        gained: gained,
        totalExperience: totalExp,
        level: expOverview['level'] as int,
        currentLevelProgressExp: expOverview['currentLevelProgressExp'] as int,
        nextLevelRequiredExp: expOverview['nextLevelRequiredExp'] as int,
        experienceToNextLevel: expOverview['experienceToNextLevel'] as int,
        sourceType: 'practice_${result.mode.name}',
      ),
    );
  }
}

PracticeMode _parseMode(String mode) {
  switch (mode) {
    case 'free':
      return PracticeMode.free;
    case 'level':
      return PracticeMode.level;
    case 'endless':
      return PracticeMode.endless;
    default:
      return PracticeMode.free;
  }
}
