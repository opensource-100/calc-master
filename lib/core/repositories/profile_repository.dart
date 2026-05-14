import 'package:calc_master/core/models/child_profile.dart';
import 'package:calc_master/core/models/grade_level.dart';

abstract class ProfileRepository {
  Future<List<ChildProfile>> loadProfiles();
  Future<ChildProfile> createProfile({
    required String displayName,
    required GradeLevel gradeLevel,
    int avatarIndex,
  });
  Future<String?> loadActiveProfileId();
  Future<void> saveActiveProfileId(String profileId);
}
