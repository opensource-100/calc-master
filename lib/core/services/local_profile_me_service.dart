import 'package:calc_master/core/models/achievement.dart';
import 'package:calc_master/core/models/profile_me_summary.dart';
import 'package:calc_master/core/services/experience_service.dart' as exp;
import 'package:calc_master/core/storage/local_database.dart';

class LocalProfileMeService {
  final LocalDatabase _db;
  final String _profileId;

  LocalProfileMeService({
    required LocalDatabase db,
    required String profileId,
  })  : _db = db,
        _profileId = profileId;

  Future<ProfileMeSummary> getSummary() async {
    final db = await _db.db;

    // Practice days: count distinct dates from practice_sessions
    final practiceDaysRows = await db.rawQuery('''
      SELECT COUNT(DISTINCT DATE(completed_at)) as days
      FROM practice_sessions
      WHERE profile_id = ? AND completed_at IS NOT NULL
    ''', [_profileId]);
    final practiceDays =
        (practiceDaysRows.first['days'] as num?)?.toInt() ?? 0;

    // Total experience
    final expRows = await db.rawQuery('''
      SELECT total_experience FROM profile_experience WHERE profile_id = ?
    ''', [_profileId]);
    final totalExperience =
        (expRows.first['total_experience'] as num?)?.toInt() ?? 0;

    // Level
    final levelInfo = exp.computeLevelFromTotalExperience(totalExperience);
    final level = levelInfo['level'] as int;
    final levelLabel = _levelToLabel(level);

    // Endless best completed count
    final endlessRows = await db.rawQuery('''
      SELECT MAX(total_count) as best_count
      FROM practice_sessions
      WHERE profile_id = ? AND mode = 'endless'
    ''', [_profileId]);
    final endlessBestCompletedCount =
        (endlessRows.first['best_count'] as num?)?.toInt();

    // Achievements
    final achievementRows = await db.rawQuery('''
      SELECT pa.id, pa.achievement_id, pa.unlocked_at,
             ac.name, ac.description, ac.icon, ac.category
      FROM profile_achievements pa
      JOIN achievement_configs ac ON ac.id = pa.achievement_id
      WHERE pa.profile_id = ?
      ORDER BY pa.unlocked_at DESC
    ''', [_profileId]);

    final achievements = achievementRows.map((row) {
      return ProfileAchievement(
        id: row['id'] as String,
        profileId: _profileId,
        achievementId: row['achievement_id'] as String,
        unlockedAt: DateTime.parse(row['unlocked_at'] as String),
        name: row['name'] as String?,
        description: row['description'] as String?,
        icon: row['icon'] as String?,
        category: row['category'] as String?,
      );
    }).toList();

    return ProfileMeSummary(
      practiceDays: practiceDays,
      totalExperience: totalExperience,
      level: level,
      levelLabel: levelLabel,
      achievements: achievements,
      endlessBestCompletedCount: endlessBestCompletedCount,
    );
  }

  String _levelToLabel(int level) {
    if (level <= 5) return '新手';
    if (level <= 10) return '学徒';
    if (level <= 20) return '熟练';
    if (level <= 30) return '专家';
    if (level <= 50) return '大师';
    return '传奇';
  }
}
