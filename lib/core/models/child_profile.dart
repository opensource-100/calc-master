import 'package:calc_master/core/models/grade_level.dart';

class ChildProfile {
  const ChildProfile({
    required this.profileId,
    required this.displayName,
    required this.gradeLevel,
    this.avatarIndex = 0,
  });

  final String profileId;
  final String displayName;
  final GradeLevel gradeLevel;
  final int avatarIndex;
}
