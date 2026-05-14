import 'dart:math';

import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/math_operation.dart';
import 'package:calc_master/core/models/math_question.dart';
import 'package:calc_master/core/models/question_spec.dart';

class MathEngine {
  MathEngine({int? seed}) : _random = Random(seed);

  final Random _random;

  List<MathQuestion> generate(QuestionSpec spec) {
    return List<MathQuestion>.generate(
      spec.questionCount,
      (_) => _buildQuestion(spec),
    );
  }

  MathQuestion _buildQuestion(QuestionSpec spec) {
    final operation = spec.operations.elementAt(
      _random.nextInt(spec.operations.length),
    );
    final maxOperand = spec.maxOperand ?? _defaultMaxOperand(spec.gradeLevel);

    switch (operation) {
      case MathOperation.add:
        final left = _random.nextInt(maxOperand + 1);
        final right = _random.nextInt(maxOperand + 1 - left);
        return MathQuestion(
          left: left,
          right: right,
          operation: operation,
          answer: left + right,
        );
      case MathOperation.subtract:
        final left = _random.nextInt(maxOperand + 1);
        final right = _random.nextInt(left + 1);
        return MathQuestion(
          left: left,
          right: right,
          operation: operation,
          answer: left - right,
        );
      case MathOperation.multiply:
        final left = _random.nextInt(10) + 1;
        final right = _random.nextInt(10) + 1;
        return MathQuestion(
          left: left,
          right: right,
          operation: operation,
          answer: left * right,
        );
      case MathOperation.divide:
        final right = _random.nextInt(9) + 1;
        final answer = _random.nextInt(10) + 1;
        return MathQuestion(
          left: right * answer,
          right: right,
          operation: operation,
          answer: answer,
        );
    }
  }

  int _defaultMaxOperand(GradeLevel level) {
    switch (level) {
      case GradeLevel.grade1:
        return 20;
      case GradeLevel.grade2:
        return 100;
      case GradeLevel.grade3:
      case GradeLevel.grade4:
        return 1000;
      case GradeLevel.grade5:
      case GradeLevel.grade6:
      case GradeLevel.unrestricted:
        return 10000;
    }
  }
}
