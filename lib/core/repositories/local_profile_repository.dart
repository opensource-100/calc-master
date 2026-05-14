import '../models/child_profile.dart';
import '../models/grade_level.dart';
import '../repositories/profile_repository.dart';
import '../storage/active_profile_store.dart';
import '../storage/local_database.dart';

/// Local implementation of ProfileRepository.
class LocalProfileRepository implements ProfileRepository {
  final LocalDatabase _db;
  final ActiveProfileStore _activeProfileStore;

  LocalProfileRepository({
    required LocalDatabase db,
    required ActiveProfileStore activeProfileStore,
  })  : _db = db,
        _activeProfileStore = activeProfileStore;

  @override
  Future<List<ChildProfile>> loadProfiles() async {
    final db = await _db.db;
    final rows = await db.query(
      'child_profiles',
      orderBy: 'created_at ASC',
    );

    return rows.map((row) {
      return ChildProfile(
        profileId: row['id'] as String,
        displayName: row['display_name'] as String,
        gradeLevel: _parseGradeLevel(row['base_grade_level'] as String),
        avatarIndex: row['avatar_index'] as int,
      );
    }).toList();
  }

  @override
  Future<ChildProfile> createProfile({
    required String displayName,
    required GradeLevel gradeLevel,
    int avatarIndex = 0,
  }) async {
    final db = await _db.db;
    final now = DateTime.now().toIso8601String();
    final profileId = 'profile-${DateTime.now().millisecondsSinceEpoch}';

    // Ensure a default parent account exists
    final existingAccount = await db.query(
      'parent_accounts',
      where: 'id = ?',
      whereArgs: ['local-user'],
    );
    if (existingAccount.isEmpty) {
      await db.insert('parent_accounts', {
        'id': 'local-user',
        'display_name': '本地用户',
        'created_at': now,
        'auth_provider': 'local',
        'agc_uid': 'local-user',
        'last_login_at': now,
      });
    }

    await db.insert('child_profiles', {
      'id': profileId,
      'parent_account_id': 'local-user',
      'display_name': displayName,
      'base_grade_level': gradeLevel.name,
      'avatar_index': avatarIndex,
      'created_at': now,
    });

    // Create associated records
    await db.insert('achievement_snapshots', {
      'id': '$profileId-achievement',
      'profile_id': profileId,
      'total_solved': 0,
      'best_streak': 0,
      'latest_achievement': '开始第一天练习',
      'updated_at': now,
    });

    await db.insert('profile_stats', {
      'profile_id': profileId,
      'total_questions': 0,
      'total_levels_completed': 0,
      'total_play_time_seconds': 0,
      'current_streak_days': 0,
      'longest_streak_days': 0,
      'updated_at': now,
    });

    await db.insert('profile_experience', {
      'profile_id': profileId,
      'total_experience': 0,
      'updated_at': now,
    });

    return ChildProfile(
      profileId: profileId,
      displayName: displayName,
      gradeLevel: gradeLevel,
      avatarIndex: avatarIndex,
    );
  }

  @override
  Future<String?> loadActiveProfileId() async {
    return _activeProfileStore.read();
  }

  @override
  Future<void> saveActiveProfileId(String profileId) async {
    await _activeProfileStore.write(profileId);
  }
}

GradeLevel _parseGradeLevel(String value) {
  return GradeLevel.values.firstWhere(
    (level) => level.name == value,
    orElse: () => GradeLevel.grade1,
  );
}
