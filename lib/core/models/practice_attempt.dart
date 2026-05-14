import 'package:calc_master/core/models/math_operation.dart';

class PracticeAttempt {
  const PracticeAttempt({
    required this.operation,
    required this.isCorrect,
    required this.elapsedMs,
    this.expression,
    this.userAnswer,
    this.correctAnswer,
  });

  final MathOperation operation;
  final bool isCorrect;
  final int elapsedMs;
  final String? expression;
  final String? userAnswer;
  final String? correctAnswer;
}
