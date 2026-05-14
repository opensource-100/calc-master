import '../models/grade_level.dart';
import '../models/home_dashboard_data.dart';
import '../repositories/home_repository.dart';
import '../storage/active_profile_store.dart';
import '../storage/local_database.dart';

/// Local implementation of HomeRepository.
class LocalHomeRepository implements HomeRepository {
  final LocalDatabase _db;
  final ActiveProfileStore _activeProfileStore;

  LocalHomeRepository({
    required LocalDatabase db,
    required ActiveProfileStore activeProfileStore,
  })  : _db = db,
        _activeProfileStore = activeProfileStore;

  String? _activeProfileId;

  @override
  Future<HomeDashboardData> loadDashboard() async {
    final db = await _db.db;

    // Get active profile info from active_profile_store
    _activeProfileId ??= await _activeProfileStore.read();
    final activeProfileId = _activeProfileId;

    if (activeProfileId == null || activeProfileId.isEmpty) {
      throw Exception('No active profile');
    }

    // Load profile
    final profileRows = await db.query(
      'child_profiles',
      where: 'id = ?',
      whereArgs: [activeProfileId],
    );

    if (profileRows.isEmpty) {
      throw Exception('Profile not found: $activeProfileId');
    }

    final profileRow = profileRows.first;
    final gradeLevel = _parseGradeLevel(profileRow['base_grade_level'] as String);

    // Load summary data
    final stats = await db.query(
      'profile_stats',
      columns: [
        'current_streak_days',
        'last_practice_date',
        'total_questions',
      ],
      where: 'profile_id = ?',
      whereArgs: [activeProfileId],
    );

    final achievements = await db.query(
      'achievement_snapshots',
      where: 'profile_id = ?',
      whereArgs: [activeProfileId],
      orderBy: 'updated_at DESC',
      limit: 1,
    );

    final starProgress = await db.query(
      'profile_level_progress',
      columns: ['stars'],
      where: 'profile_id = ?',
      whereArgs: [activeProfileId],
    );

    final totalStars = starProgress.fold<int>(
        0, (sum, row) => sum + (row['stars'] as int));

    final streakDays = stats.isNotEmpty
        ? _resolveVisibleStreakDays(
            currentStreakDays: stats.first['current_streak_days'] as int,
            lastPracticeDate: stats.first['last_practice_date'] as String?,
          )
        : 0;

    // Recent result
    final recentSessions = await db.query(
      'practice_sessions',
      where: 'profile_id = ?',
      whereArgs: [activeProfileId],
      orderBy: 'completed_at DESC',
      limit: 1,
    );

    // Today recommendation
    final recommendations = await db.query(
      'today_recommendations',
      where: 'profile_id = ?',
      whereArgs: [activeProfileId],
      orderBy: 'updated_at DESC',
      limit: 1,
    );

    return HomeDashboardData(
      profile: HomeProfile(
        profileId: profileRow['id'] as String,
        displayName: profileRow['display_name'] as String,
        gradeLevel: gradeLevel,
        avatarIndex: profileRow['avatar_index'] as int,
      ),
      summary: HomeSummary(
        streakDays: streakDays,
        totalSolved: achievements.isNotEmpty
            ? achievements.first['total_solved'] as int
            : 0,
        totalStars: totalStars,
        bestStreak: achievements.isNotEmpty
            ? achievements.first['best_streak'] as int
            : 0,
        latestAchievement: achievements.isNotEmpty
            ? achievements.first['latest_achievement'] as String
            : '开始第一天练习',
        endlessBestCompletedCount: null,
      ),
      recentResult: recentSessions.isNotEmpty
          ? HomeRecentResult(
              score: recentSessions.first['score'] as int,
              accuracy:
                  (recentSessions.first['accuracy'] as num).toDouble(),
              averageSeconds:
                  (recentSessions.first['average_seconds'] as num).toDouble(),
              totalCount: recentSessions.first['total_count'] as int,
              correctCount: recentSessions.first['correct_count'] as int,
              completedAt: recentSessions.first['completed_at'] as String,
            )
          : HomeRecentResult(
              score: 0,
              accuracy: 0,
              averageSeconds: 0,
              totalCount: 0,
              correctCount: 0,
              completedAt: DateTime.now().toIso8601String(),
            ),
      todayPractice: recommendations.isNotEmpty
          ? _buildTodayPractice(recommendations.first)
          : HomeTodayPractice(
              title: '开始练习',
              subtitle: '今天做一组口算吧',
              mode: 'free',
              recommendedQuestionCount: 20,
              pendingLabel: '自由练习',
              currentLevel: 1,
              totalLevels: 50,
            ),
    );
  }

  int _resolveVisibleStreakDays({
    required int currentStreakDays,
    required String? lastPracticeDate,
  }) {
    if (lastPracticeDate == null) return 0;

    final today = _formatDate(DateTime.now());
    final yesterday = _formatDate(DateTime.now().subtract(const Duration(days: 1)));

    return (lastPracticeDate == today || lastPracticeDate == yesterday)
        ? currentStreakDays
        : 0;
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  HomeTodayPractice _buildTodayPractice(Map<String, dynamic> row) {
    return HomeTodayPractice(
      title: row['title'] as String,
      subtitle: row['subtitle'] as String,
      mode: row['mode'] as String,
      recommendedQuestionCount: row['recommended_question_count'] as int,
      pendingLabel: row['pending_label'] as String,
      currentLevel: 1,
      totalLevels: 50,
    );
  }
}

GradeLevel _parseGradeLevel(String value) {
  return GradeLevel.values.firstWhere(
    (level) => level.name == value,
    orElse: () => GradeLevel.grade1,
  );
}
