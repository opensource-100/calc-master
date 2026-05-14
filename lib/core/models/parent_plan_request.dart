import 'package:calc_master/core/models/grade_level.dart';

class ParentPlanRequest {
  const ParentPlanRequest({
    required this.gradeLevel,
    required this.problemSummary,
    required this.minutesPerDay,
  });

  final GradeLevel gradeLevel;
  final String problemSummary;
  final int minutesPerDay;
}
