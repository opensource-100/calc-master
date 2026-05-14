import 'package:calc_master/core/models/math_operation.dart';
import 'package:calc_master/core/models/practice_attempt.dart';
import 'package:calc_master/core/models/practice_mode.dart';

class PracticeResult {
  const PracticeResult({
    this.id,
    required this.mode,
    required this.totalCount,
    required this.correctCount,
    required this.averageElapsedMs,
    this.totalElapsedMs = 0,
    required this.operationMistakes,
    this.gainedExperience,
    this.title,
    this.subtitle,
    this.completedAt,
    this.stars,
    this.attemptDetails,
  });

  factory PracticeResult.fromAttempts({
    required PracticeMode mode,
    required List<PracticeAttempt> attempts,
    String? title,
    String? subtitle,
    DateTime? completedAt,
    int? stars,
    List<Map<String, dynamic>>? attemptDetails,
  }) {
    final correctCount = attempts.where((attempt) => attempt.isCorrect).length;
    final totalElapsed = attempts.fold<int>(
      0,
      (sum, attempt) => sum + attempt.elapsedMs,
    );
    final operationMistakes = <MathOperation, int>{};
    for (final attempt in attempts.where((attempt) => !attempt.isCorrect)) {
      operationMistakes.update(
        attempt.operation,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }

    return PracticeResult(
      mode: mode,
      id: null,
      totalCount: attempts.length,
      correctCount: correctCount,
      averageElapsedMs: attempts.isEmpty ? 0 : totalElapsed ~/ attempts.length,
      totalElapsedMs: totalElapsed,
      operationMistakes: operationMistakes,
      gainedExperience: null,
      title: title,
      subtitle: subtitle,
      completedAt: completedAt,
      stars: stars,
      attemptDetails: attemptDetails ??
          attempts
              .map(
                (attempt) => <String, dynamic>{
                  'expression': attempt.expression ?? '',
                  'userAnswer': attempt.userAnswer ?? '',
                  'correctAnswer': attempt.correctAnswer ?? '',
                  'isCorrect': attempt.isCorrect,
                  'elapsedMs': attempt.elapsedMs,
                },
              )
              .toList(growable: false),
    );
  }

  final PracticeMode mode;
  final String? id;
  final int totalCount;
  final int correctCount;
  final int averageElapsedMs;
  final int totalElapsedMs;
  final Map<MathOperation, int> operationMistakes;
  final int? gainedExperience;
  final String? title;
  final String? subtitle;
  final DateTime? completedAt;
  final int? stars;
  final List<Map<String, dynamic>>? attemptDetails;

  double get accuracy => totalCount == 0 ? 0 : correctCount / totalCount;
  int get score => totalCount == 0 ? 0 : (accuracy * 100).round();
  String get displayTitle => title ?? mode.label;
}
