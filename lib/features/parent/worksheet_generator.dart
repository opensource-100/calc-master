import 'package:calc_master/core/models/question_spec.dart';
import 'package:calc_master/features/practice/math_engine.dart';

class WorksheetQuestion {
  const WorksheetQuestion({required this.expression});

  final String expression;
}

class Worksheet {
  const Worksheet({
    required this.title,
    required this.questions,
  });

  final String title;
  final List<WorksheetQuestion> questions;
}

class WorksheetGenerator {
  WorksheetGenerator({MathEngine? engine}) : _engine = engine ?? MathEngine();

  final MathEngine _engine;

  Worksheet generate(QuestionSpec spec) {
    return Worksheet(
      title: '${spec.gradeLevel.label}口算练习',
      questions: _engine
          .generate(spec)
          .map((question) => WorksheetQuestion(expression: question.expression))
          .toList(growable: false),
    );
  }

  Worksheet fromExpressions({
    required String title,
    required List<String> expressions,
  }) {
    return Worksheet(
      title: title,
      questions: expressions
          .map((expression) => WorksheetQuestion(expression: expression))
          .toList(growable: false),
    );
  }
}
