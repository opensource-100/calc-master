import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/math_operation.dart';

List<MathOperation> allowedOperationsForGrade(GradeLevel gradeLevel) {
  switch (gradeLevel) {
    case GradeLevel.grade1:
    case GradeLevel.grade2:
      return const <MathOperation>[
        MathOperation.add,
        MathOperation.subtract,
      ];
    case GradeLevel.grade3:
    case GradeLevel.grade4:
    case GradeLevel.grade5:
    case GradeLevel.grade6:
    case GradeLevel.unrestricted:
      return const <MathOperation>[
        MathOperation.add,
        MathOperation.subtract,
        MathOperation.multiply,
        MathOperation.divide,
      ];
  }
}

Set<MathOperation> defaultSelectedOperationsForGrade(GradeLevel gradeLevel) {
  final allowedOperations = allowedOperationsForGrade(gradeLevel);
  return <MathOperation>{allowedOperations.first};
}
