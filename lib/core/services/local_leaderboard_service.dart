import 'package:calc_master/core/models/leaderboard_snapshot.dart';
import 'package:calc_master/core/services/experience_service.dart' as exp;
import 'package:calc_master/core/storage/active_profile_store.dart';
import 'package:calc_master/core/storage/local_database.dart';

class LocalLeaderboardService {
  final LocalDatabase _db;
  final ActiveProfileStore _activeProfileStore;

  LocalLeaderboardService({
    required LocalDatabase db,
    required ActiveProfileStore activeProfileStore,
  })  : _db = db,
        _activeProfileStore = activeProfileStore;

  Future<LeaderboardSnapshot> getExperienceLeaderboard() async {
    final db = await _db.db;
    final currentProfileId = await _activeProfileStore.read();

    final rows = await db.rawQuery('''
      SELECT pe.profile_id, cp.display_name, cp.base_grade_level,
             cp.avatar_index, pe.total_experience
      FROM profile_experience pe
      JOIN child_profiles cp ON cp.id = pe.profile_id
      ORDER BY pe.total_experience DESC
      LIMIT 50
    ''');

    final topEntries = <LeaderboardEntry>[];
    LeaderboardEntry? currentEntry;

    var rank = 1;
    for (final row in rows) {
      final profileId = row['profile_id'] as String;
      final displayName = row['display_name'] as String;
      final gradeLevel = row['base_grade_level'] as String? ?? 'grade1';
      final avatarIndex = (row['avatar_index'] as num?)?.toInt() ?? 0;
      final totalExperience = (row['total_experience'] as num?)?.toInt() ?? 0;
      final levelInfo = exp.computeLevelFromTotalExperience(totalExperience);
      final level = levelInfo['level'] as int;
      final isCurrent = profileId == currentProfileId;

      final entry = LeaderboardEntry(
        rank: rank,
        profileId: profileId,
        displayName: displayName,
        gradeLevel: gradeLevel,
        avatarIndex: avatarIndex,
        totalExperience: totalExperience,
        level: level,
        isCurrentProfile: isCurrent,
      );

      topEntries.add(entry);
      if (isCurrent) {
        currentEntry = entry;
      }
      rank++;
    }

    // If current profile is not in the leaderboard at all, create a placeholder
    if (currentEntry == null && currentProfileId != null) {
      final currentRows = await db.rawQuery('''
        SELECT pe.total_experience, cp.display_name, cp.base_grade_level, cp.avatar_index
        FROM profile_experience pe
        JOIN child_profiles cp ON cp.id = pe.profile_id
        WHERE pe.profile_id = ?
      ''', [currentProfileId]);

      if (currentRows.isNotEmpty) {
        final row = currentRows.first;
        final totalExperience = (row['total_experience'] as num?)?.toInt() ?? 0;
        final levelInfo = exp.computeLevelFromTotalExperience(totalExperience);
        currentEntry = LeaderboardEntry(
          rank: rank,
          profileId: currentProfileId,
          displayName: row['display_name'] as String,
          gradeLevel: row['base_grade_level'] as String? ?? 'grade1',
          avatarIndex: (row['avatar_index'] as num?)?.toInt() ?? 0,
          totalExperience: totalExperience,
          level: levelInfo['level'] as int,
          isCurrentProfile: true,
        );
      } else {
        currentEntry = const LeaderboardEntry(
          rank: 1,
          profileId: 'unknown',
          displayName: '未知用户',
          gradeLevel: 'grade1',
          avatarIndex: 0,
          totalExperience: 0,
          level: 1,
          isCurrentProfile: true,
        );
      }
    }

    return LeaderboardSnapshot(
      topEntries: topEntries,
      currentProfile: currentEntry ?? const LeaderboardEntry(
        rank: 1,
        profileId: 'unknown',
        displayName: '未知用户',
        gradeLevel: 'grade1',
        avatarIndex: 0,
        totalExperience: 0,
        level: 1,
        isCurrentProfile: true,
      ),
    );
  }
}
