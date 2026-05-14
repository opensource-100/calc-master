import 'package:calc_master/core/models/math_operation.dart';

class MathQuestion {
  const MathQuestion({
    required this.left,
    required this.right,
    required this.operation,
    required this.answer,
  });

  final int left;
  final int right;
  final MathOperation operation;
  final int answer;

  String get expression => '$left ${operation.symbol} $right';
}
