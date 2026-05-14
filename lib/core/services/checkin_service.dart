import 'dart:math';
import 'package:sqflite/sqflite.dart';

import '../storage/local_database.dart';

/// Check-in service for daily practice streak tracking.
/// Ported from backend/src/checkin/checkin.service.ts
class CheckInService {
  final LocalDatabase _db;

  CheckInService(this._db);

  /// Formats a date as "YYYY-MM-DD" in Asia/Shanghai timezone.
  String formatCheckInDate(DateTime date) {
    // Convert to UTC+8
    final shanghaiDate = date.toUtc().add(const Duration(hours: 8));
    return '${shanghaiDate.year.toString().padLeft(4, '0')}-'
        '${shanghaiDate.month.toString().padLeft(2, '0')}-'
        '${shanghaiDate.day.toString().padLeft(2, '0')}';
  }

  /// Shifts a date string by the given number of days.
  String shiftDateString(String date, int days) {
    final parts = date.split('-').map(int.parse).toList();
    final d = DateTime.utc(parts[0], parts[1], parts[2]);
    final shifted = d.add(Duration(days: days));
    return '${shifted.year.toString().padLeft(4, '0')}-'
        '${shifted.month.toString().padLeft(2, '0')}-'
        '${shifted.day.toString().padLeft(2, '0')}';
  }

  /// Gets the visible streak days (0 if streak is broken).
  Future<int> resolveVisibleStreakDays(String profileId) async {
    final db = await _db.db;
    final stats = await db.query(
      'profile_stats',
      columns: ['current_streak_days', 'last_practice_date'],
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );

    if (stats.isEmpty || stats.first['last_practice_date'] == null) {
      return 0;
    }

    final today = formatCheckInDate(DateTime.now());
    final yesterday = shiftDateString(today, -1);
    final lastPracticeDate = stats.first['last_practice_date'] as String;
    final currentStreak = stats.first['current_streak_days'] as int;

    if (lastPracticeDate == today || lastPracticeDate == yesterday) {
      return currentStreak;
    }

    return 0;
  }

  /// Gets the check-in status for a profile.
  Future<Map<String, dynamic>> getCheckInStatus(String profileId) async {
    final db = await _db.db;
    final today = formatCheckInDate(DateTime.now());

    final rows = await db.query(
      'daily_checkins',
      columns: ['checkin_date'],
      where: 'profile_id = ?',
      whereArgs: [profileId],
      orderBy: 'checkin_date DESC',
    );

    final checkedInDates = rows.map((r) => r['checkin_date'] as String).toList();
    final todayCheckedIn = checkedInDates.contains(today);
    final currentStreak = await resolveVisibleStreakDays(profileId);

    return {
      'profileId': profileId,
      'todayCheckedIn': todayCheckedIn,
      'currentStreak': currentStreak,
      'checkedInDates': checkedInDates,
    };
  }

  /// Marks a practice session as complete for today's check-in.
  Future<Map<String, dynamic>> completePractice(String profileId) async {
    final db = await _db.db;
    final today = formatCheckInDate(DateTime.now());

    // Get or create profile stats
    final existingStats = await db.query(
      'profile_stats',
      columns: ['current_streak_days', 'longest_streak_days', 'last_practice_date'],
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
        'last_practice_date': null,
        'updated_at': DateTime.now().toIso8601String(),
      });
    }

    final stats = existingStats.isEmpty
        ? {'current_streak_days': 0, 'longest_streak_days': 0, 'last_practice_date': null}
        : existingStats.first;

    final lastPracticeDate = stats['last_practice_date'] as String?;
    if (lastPracticeDate == today) {
      return getCheckInStatus(profileId);
    }

    final currentStreak = stats['current_streak_days'] as int;
    final longestStreak = stats['longest_streak_days'] as int;
    final yesterday = shiftDateString(today, -1);

    final nextStreak = lastPracticeDate == yesterday ? currentStreak + 1 : 1;
    final nextLongest = max(longestStreak, nextStreak);

    // Upsert daily checkin
    await db.insert(
      'daily_checkins',
      {
        'id': '$profileId-checkin-$today',
        'profile_id': profileId,
        'checkin_date': today,
        'streak_days': nextStreak,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    // Update profile stats
    await db.update(
      'profile_stats',
      {
        'current_streak_days': nextStreak,
        'longest_streak_days': nextLongest,
        'last_practice_date': today,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'profile_id = ?',
      whereArgs: [profileId],
    );

    return getCheckInStatus(profileId);
  }

  /// Gets the check-in history for a profile.
  Future<List<String>> getCheckInHistory(String profileId, {int monthsBack = 3}) async {
    final db = await _db.db;
    final threeMonthsAgo = DateTime.now().subtract(Duration(days: monthsBack * 30));
    final startDate = threeMonthsAgo.toIso8601String().substring(0, 10);

    final rows = await db.query(
      'daily_checkins',
      columns: ['checkin_date'],
      where: 'profile_id = ? AND checkin_date >= ?',
      whereArgs: [profileId, startDate],
      orderBy: 'checkin_date DESC',
    );

    return rows.map((r) => r['checkin_date'] as String).toList();
  }
}
