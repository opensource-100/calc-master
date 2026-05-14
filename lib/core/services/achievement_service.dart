import 'dart:convert';
import 'dart:math';

import 'package:calc_master/core/models/achievement_wall.dart';

import '../storage/local_database.dart';
import 'condition_evaluator.dart';

/// Achievement service for checking and tracking achievements.
/// Ported from backend/src/achievements/achievement.service.ts
class AchievementService {
  final LocalDatabase _db;
  final ConditionEvaluator _evaluator = ConditionEvaluator();

  AchievementService(this._db);

  /// Counts unique practice days within a rolling window.
  int countUniquePracticeDaysWithinRollingDays(
    List<Map<String, dynamic>> sessions,
    int days,
  ) {
    if (sessions.isEmpty) return 0;

    final latestCompletedAt = DateTime.parse(sessions.first['completed_at'] as String);
    final start = latestCompletedAt.subtract(Duration(days: days - 1));

    final practiceDays = <String>{};
    for (final session in sessions) {
      final completedAt = DateTime.parse(session['completed_at'] as String);
      if (completedAt.isAfter(start) || completedAt.isAtSameMomentAs(start)) {
        if (completedAt.isBefore(latestCompletedAt) ||
            completedAt.isAtSameMomentAs(latestCompletedAt)) {
          practiceDays.add(
              (session['completed_at'] as String).substring(0, 10));
        }
      }
    }

    return practiceDays.length;
  }

  /// Computes current streak days from practice sessions.
  int computeCurrentStreakDays(List<Map<String, dynamic>> sessions) {
    if (sessions.isEmpty) return 0;

    final dates = <String>{};
    for (final session in sessions) {
      dates.add((session['completed_at'] as String).substring(0, 10));
    }
    final sortedDates = dates.toList()..sort((a, b) => b.compareTo(a));

    var streak = 1;
    for (var i = 1; i < sortedDates.length; i++) {
      final previous = DateTime.parse('${sortedDates[i - 1]}T00:00:00.000Z');
      final current = DateTime.parse('${sortedDates[i]}T00:00:00.000Z');
      final diff =
          (previous.difference(current).inSeconds / (24 * 60 * 60)).round();

      if (diff == 1) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  /// Computes the stats context needed for achievement evaluation.
  Future<Map<String, dynamic>> computeStats(String profileId) async {
    final db = await _db.db;

    final sessions = await db.query(
      'practice_sessions',
      columns: [
        'mode', 'score', 'accuracy', 'average_seconds',
        'total_count', 'correct_count', 'completed_at', 'stars'
      ],
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'completed_at DESC',
    );

    final progressRows = await db.query(
      'profile_level_progress',
      columns: ['stars', 'max_streak'],
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );

    final chapterRows = await db.query(
      'profile_chapter_progress',
      columns: ['completed_levels'],
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );

    final totalQuestions =
        sessions.fold<int>(0, (sum, s) => sum + (s['total_count'] as int));
    final totalSessions = sessions.length;
    final weeklyPracticeCount =
        countUniquePracticeDaysWithinRollingDays(sessions, 7);
    final monthlyPracticeCount =
        countUniquePracticeDaysWithinRollingDays(sessions, 30);

    final morningPracticeDays = <String>{};
    for (final session in sessions) {
      final completedAt = session['completed_at'] as String;
      final hour = int.tryParse(completedAt.substring(11, 13)) ?? 0;
      if (hour >= 5 && hour <= 11) {
        morningPracticeDays.add(completedAt.substring(0, 10));
      }
    }

    var consecutiveAccuracy90Count = 0;
    for (final session in sessions) {
      if ((session['accuracy'] as num).toDouble() * 100 >= 90) {
        consecutiveAccuracy90Count++;
      } else {
        break;
      }
    }

    final latest7 = sessions.take(7).toList();
    final previous7 = sessions.skip(7).take(7).toList();
    final latest5 = sessions.take(5).toList();
    final previous5 = sessions.skip(5).take(5).toList();

    double? average(List<double> values) =>
        values.isEmpty ? null : values.reduce((a, b) => a + b) / values.length;

    final latest7AverageAccuracy = average(
        latest7.map((s) => (s['accuracy'] as num).toDouble() * 100).toList());
    final previous7AverageAccuracy = average(
        previous7.map((s) => (s['accuracy'] as num).toDouble() * 100).toList());
    final latest5AverageAccuracy = average(
        latest5.map((s) => (s['accuracy'] as num).toDouble() * 100).toList());
    final latest5AverageSeconds =
        average(latest5.map((s) => (s['average_seconds'] as num).toDouble()).toList());
    final previous5AverageSeconds = average(
        previous5.map((s) => (s['average_seconds'] as num).toDouble()).toList());

    final accuracyImprovement7 = latest7AverageAccuracy != null &&
            previous7AverageAccuracy != null
        ? latest7AverageAccuracy - previous7AverageAccuracy
        : 0.0;

    final speedImprovementRate5 = latest5AverageSeconds != null &&
            previous5AverageSeconds != null &&
            previous5AverageSeconds > 0
        ? ((previous5AverageSeconds - latest5AverageSeconds) /
                previous5AverageSeconds) *
            100
        : 0.0;

    final totalThreeStarCount = progressRows
        .where((r) => (r['stars'] as int) == 3)
        .length;
    final maxStreakRecord = progressRows.isEmpty
        ? 0
        : progressRows
            .map((r) => (r['max_streak'] as int? ?? 0))
            .reduce(max);

    return {
      'totalSessions': totalSessions,
      'totalQuestions': totalQuestions,
      'currentStreakDays': computeCurrentStreakDays(sessions),
      'weeklyPracticeCount': weeklyPracticeCount,
      'monthlyPracticeCount': monthlyPracticeCount,
      'morningPracticeDays': morningPracticeDays.length,
      'consecutiveAccuracy90Count': consecutiveAccuracy90Count,
      'latest7AverageAccuracy': latest7AverageAccuracy,
      'previous7AverageAccuracy': previous7AverageAccuracy,
      'latest5AverageAccuracy': latest5AverageAccuracy,
      'latest5AverageSeconds': latest5AverageSeconds,
      'previous5AverageSeconds': previous5AverageSeconds,
      'accuracyImprovement7': accuracyImprovement7,
      'speedImprovementRate5': speedImprovementRate5,
      'totalThreeStarCount': totalThreeStarCount,
      'maxStreakRecord': maxStreakRecord,
      'chapterCompletedCount': chapterRows
          .where((r) => (r['completed_levels'] as int) > 0)
          .length,
      'recommendedQualifiedCount': sessions
          .where((s) =>
              (s['total_count'] as int) >= 10 &&
              (s['accuracy'] as num).toDouble() >= 0.85)
          .length,
    };
  }

  /// Builds the evaluation context for achievement conditions.
  Future<Map<String, dynamic>> buildContext(
    String profileId, {
    Map<String, dynamic>? eventData,
  }) async {
    final stats = await computeStats(profileId);
    return {
      'profile': {'id': profileId},
      'stats': {
        'totalSessions': stats['totalSessions'],
        'totalQuestions': stats['totalQuestions'],
        'currentStreakDays': stats['currentStreakDays'],
        'weeklyPracticeCount': stats['weeklyPracticeCount'],
        'monthlyPracticeCount': stats['monthlyPracticeCount'],
        'morningPracticeDays': stats['morningPracticeDays'],
        'consecutiveAccuracy90Count': stats['consecutiveAccuracy90Count'],
        'accuracyImprovement7': stats['accuracyImprovement7'],
        'speedImprovementRate5': stats['speedImprovementRate5'],
        'latest5AverageAccuracyPercent': stats['latest5AverageAccuracy'],
        'totalThreeStarCount': stats['totalThreeStarCount'],
        'maxStreakRecord': stats['maxStreakRecord'],
        'chapterCompletedCount': stats['chapterCompletedCount'],
        'recommendedQualifiedCount': stats['recommendedQualifiedCount'],
      },
      'event': eventData ?? {},
    };
  }

  /// Checks and unlocks achievements for a given event.
  Future<List<Map<String, dynamic>>> checkTrigger({
    required String profileId,
    required String eventType,
    required Map<String, dynamic> eventData,
  }) async {
    final db = await _db.db;

    final configs = await db.query(
      'achievement_configs',
      where: 'trigger_event = ?',
      whereArgs: [eventType],
      orderBy: 'id ASC',
    );

    final unlockedRows = await db.query(
      'profile_achievements',
      columns: ['achievement_id'],
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );

    final unlockedIds =
        unlockedRows.map((r) => r['achievement_id'] as String).toSet();
    final unlocked = <Map<String, dynamic>>[];

    for (final config in configs) {
      if (unlockedIds.contains(config['id'])) continue;

      final conditions =
          config['conditions_json'] != null
              ? (config['conditions_json'] as String).isNotEmpty
                  ? List<dynamic>.from(
                      _parseJsonSafe(config['conditions_json'] as String))
                  : []
              : [];

      final context = await buildContext(profileId, eventData: eventData);

      if (!_evaluator.evaluate(conditions, context)) continue;

      final unlockedAt = DateTime.now().toIso8601String();
      await db.insert('profile_achievements', {
        'id': '$profileId-${config['id']}-$unlockedAt',
        'profile_id': profileId,
        'achievement_id': config['id'],
        'unlocked_at': unlockedAt,
        'context_snapshot': eventData.isNotEmpty
            ? _toJsonStringSafe(eventData)
            : null,
      });

      unlocked.add({
        'id': config['id'],
        'name': config['name'],
        'description': config['description'],
        'category': config['category'],
        'icon': config['icon'],
        'unlockedAt': unlockedAt,
      });
      unlockedIds.add(config['id'] as String);
    }

    return unlocked;
  }

  /// Gets all profile achievements.
  Future<List<Map<String, dynamic>>> getProfileAchievements(
      String profileId) async {
    final db = await _db.db;

    final rows = await db.query(
      'profile_achievements',
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'unlocked_at DESC',
    );

    final results = <Map<String, dynamic>>[];
    for (final row in rows) {
      final config = await db.query(
        'achievement_configs',
        where: 'id = ?',
        whereArgs: [row['achievement_id']],
      );

      if (config.isNotEmpty) {
        results.add({
          'id': row['id'],
          'profileId': row['profile_id'],
          'achievementId': row['achievement_id'],
          'unlockedAt': row['unlocked_at'],
          'name': config.first['name'],
          'description': config.first['description'],
          'icon': config.first['icon'],
          'category': config.first['category'],
        });
      }
    }

    return results;
  }

  /// Gets unlocked achievement IDs.
  Future<List<String>> getUnlockedAchievementIds(String profileId) async {
    final db = await _db.db;
    final rows = await db.query(
      'profile_achievements',
      columns: ['achievement_id'],
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );
    return rows.map((r) => r['achievement_id'] as String).toList();
  }

  /// Gets achievement status with progress.
  Future<Map<String, dynamic>> getAchievementStatus(String profileId) async {
    final db = await _db.db;

    final configs =
        await db.query('achievement_configs', orderBy: 'category ASC, id ASC');
    final unlockedIds = await getUnlockedAchievementIds(profileId);
    final unlockedSet = unlockedIds.toSet();

    final categories = <String, List<Map<String, dynamic>>>{};

    for (final config in configs) {
      final isUnlocked = unlockedSet.contains(config['id']);
      final progress = isUnlocked
          ? {
              'progressCurrent': null,
              'progressTarget': null,
              'statusLabel': '已达成',
              'progressLabel': '已达成',
            }
          : await deriveProgress(config as Map<String, dynamic>, profileId);

      final item = {
        'id': config['id'],
        'category': config['category'],
        'name': config['name'],
        'description': config['description'],
        'icon': config['icon'],
        'isUnlocked': isUnlocked,
        'unlockedAt': null,
        'progressCurrent': progress['progressCurrent'],
        'progressTarget': progress['progressTarget'],
        'statusLabel': progress['statusLabel'],
        'progressLabel': progress['progressLabel'],
        'isHighlighted': false,
      };

      final categoryId = config['category'] as String;
      categories.putIfAbsent(categoryId, () => []);
      categories[categoryId]!.add(item);
    }

    final unlockedAchievements = unlockedIds.length;
    final totalConfigs = configs.length;

    final categoryResponses = categories.entries.map((entry) {
      final sorted = [...entry.value]
        ..sort((a, b) {
          if (a['isUnlocked'] != b['isUnlocked']) {
            return (a['isUnlocked'] as bool) ? -1 : 1;
          }
          return (a['name'] as String)
              .compareTo(b['name'] as String);
        });

      final highlight = sorted.isNotEmpty ? sorted.first : null;

      return {
        'id': entry.key,
        'label': _categoryLabels[entry.key] ?? entry.key,
        'highlightAchievementId': highlight?['id'],
        'achievements': sorted.map((item) {
          item['isHighlighted'] = item['id'] == highlight?['id'];
          return item;
        }).toList(),
      };
    }).toList();

    return {
      'summary': {
        'total': totalConfigs,
        'unlocked': unlockedAchievements,
        'habitsUnlocked': unlockedIds
            .where((id) => id.startsWith('habit_'))
            .length,
        'progressUnlocked': unlockedIds
            .where((id) => id.startsWith('progress_'))
            .length,
        'challengesUnlocked': unlockedIds
            .where((id) => id.startsWith('challenge_'))
            .length,
        'latestUnlockedAchievementId':
            unlockedAchievements > 0 ? unlockedIds.first : null,
      },
      'categories': categoryResponses,
    };
  }

  /// Builds the achievement wall response for the achievements page.
  Future<AchievementWallResponse> getAchievementWall(String profileId) async {
    final db = await _db.db;

    final configs = await db.query('achievement_configs');
    final presentations = await db.query('achievement_presentations');
    final unlockedIds = await getUnlockedAchievementIds(profileId);
    final unlockedSet = unlockedIds.toSet();

    final unlockedAchievementIdsList = <String>{};
    for (final config in configs) {
      if (unlockedSet.contains(config['id'])) {
        unlockedAchievementIdsList.add(config['id'] as String);
      }
    }

    // Group presentations by section
    final sectionMap = <String, List<Map<String, dynamic>>>{};
    for (final p in presentations) {
      final sectionId = p['section_id'] as String;
      sectionMap.putIfAbsent(sectionId, () => []);
      sectionMap[sectionId]!.add(p);
    }

    final sections = <AchievementWallSection>[];
    for (final entry in sectionMap.entries) {
      final sectionId = entry.key;
      final items = <AchievementWallItem>[];
      AchievementWallMajorCard? majorCard;

      for (final p in entry.value) {
        final achievementId = p['achievement_id'] as String;
        final isUnlocked = unlockedSet.contains(achievementId);
        final config = configs.firstWhere(
          (c) => c['id'] == achievementId,
          orElse: () => <String, dynamic>{},
        );

        if (config.isEmpty) continue;

        final wallItem = AchievementWallItem(
          achievementId: achievementId,
          name: p['display_name'] as String,
          icon: p['icon_name'] as String,
          status: isUnlocked ? 'unlocked' : 'locked',
          statusText: isUnlocked ? '已达成' : '未达成',
          isUnlocked: isUnlocked,
          tone: isUnlocked ? 'unlocked' : 'locked',
        );

        if ((p['is_major_candidate'] as int) == 1 && majorCard == null) {
          majorCard = AchievementWallMajorCard(
            achievementId: achievementId,
            name: p['major_card_title'] as String,
            subtitle: p['major_card_subtitle'] as String,
            icon: p['icon_name'] as String,
            rewardText: p['major_reward_text'] as String,
            status: isUnlocked ? 'unlocked' : 'locked',
            statusText: isUnlocked ? '已达成' : '未达成',
            tone: isUnlocked ? 'unlocked' : 'locked',
            layout: p['major_style'] as String? ?? 'default',
            progressValue: null,
            progressMeta: null,
          );
        }

        items.add(wallItem);
      }

      if (items.isEmpty) continue;

      majorCard ??= AchievementWallMajorCard(
        achievementId: items.first.achievementId,
        name: items.first.name,
        subtitle: items.first.statusText,
        icon: items.first.icon,
        rewardText: '',
        status: items.first.status,
        statusText: items.first.statusText,
        tone: items.first.tone,
        layout: 'default',
        progressValue: null,
        progressMeta: null,
      );

      sections.add(AchievementWallSection(
        id: sectionId,
        title: entry.value.first['section_title'] as String,
        order: entry.value.first['section_order'] as int,
        majorCard: majorCard,
        items: items,
      ));
    }

    sections.sort((a, b) => a.order.compareTo(b.order));

    return AchievementWallResponse(
      pageTitle: '成就勋章',
      pageSubtitle: '完成挑战解锁成就',
      sections: sections,
    );
  }

  /// Derives progress for a single achievement.
  Future<Map<String, dynamic>> deriveProgress(
    Map<String, dynamic> achievement,
    String profileId,
  ) async {
    final context = await buildContext(profileId);
    final conditions = achievement['conditions_json'] != null
        ? _parseJsonSafe(achievement['conditions_json'] as String)
        : [];

    final primaryCondition = conditions.firstWhere(
      (c) => ['gte', 'eq', 'lte'].contains(c['operator']),
      orElse: () => null,
    );

    if (primaryCondition == null) {
      return {
        'progressCurrent': null,
        'progressTarget': null,
        'statusLabel': '进行中',
        'progressLabel': '进行中',
      };
    }

    final field = primaryCondition['field'] as String;
    final keys = field.split('.');
    dynamic rawCurrent = context;
    for (final key in keys) {
      if (rawCurrent is Map) {
        rawCurrent = rawCurrent[key];
      } else {
        rawCurrent = null;
        break;
      }
    }

    final numericCurrent = rawCurrent is num ? rawCurrent : null;
    final numericTarget =
        primaryCondition['value'] is num ? primaryCondition['value'] : null;

    if (numericCurrent == null || numericTarget == null) {
      return {
        'progressCurrent': null,
        'progressTarget': null,
        'statusLabel': '进行中',
        'progressLabel': '进行中',
      };
    }

    return {
      'progressCurrent': numericCurrent,
      'progressTarget': numericTarget,
      'statusLabel': '进行中',
      'progressLabel':
          '${min(numericCurrent.round(), numericTarget as int)}/$numericTarget',
    };
  }

  static const _categoryLabels = {
    'habits': '习惯类',
    'progress': '进步类',
    'challenges': '挑战类',
  };

  dynamic _parseJsonSafe(String json) {
    try {
      return _dynamicDecode(json);
    } catch (_) {
      return [];
    }
  }

  String _toJsonStringSafe(Map<String, dynamic> data) {
    try {
      return _encodeJson(data);
    } catch (_) {
      return '{}';
    }
  }

  // Minimal JSON parsing without dart:convert to avoid num type issues
  dynamic _dynamicDecode(String json) {
    // Use dart:convert since it's available
    return jsonDecode(json);
  }

  String _encodeJson(Map<String, dynamic> data) {
    return jsonEncode(data);
  }
}
