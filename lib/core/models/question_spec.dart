import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/math_operation.dart';

class QuestionSpec {
  const QuestionSpec({
    required this.gradeLevel,
    required this.operations,
    required this.questionCount,
    this.allowCarry = false,
    this.allowBorrow = false,
    this.maxOperand,
    this.isTimed = false,
  });

  final GradeLevel gradeLevel;
  final Set<MathOperation> operations;
  final int questionCount;
  final bool allowCarry;
  final bool allowBorrow;
  final int? maxOperand;
  final bool isTimed;
}
