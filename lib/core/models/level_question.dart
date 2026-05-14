/// A single question in level (闯关) mode.
class LevelQuestion {
  final int index;
  final String expressionText;
  final String operation;
  final String answerKind;
  final String inputMode;
  final String answerText;

  LevelQuestion({
    required this.index,
    required this.expressionText,
    required this.operation,
    required this.answerKind,
    required this.inputMode,
    required this.answerText,
  });

  /// Alias used by the question_runner_controller adapter.
  String get expression => expressionText;
}

/// An answer submission in level mode.
class LevelAnswer {
  final int questionIndex;
  final String userAnswer;
  final int elapsedMs;

  LevelAnswer({
    required this.questionIndex,
    required this.userAnswer,
    required this.elapsedMs,
  });
}

/// Response from starting a level session.
class StartLevelResponse {
  final String sessionId;
  final List<LevelQuestion> questions;

  StartLevelResponse({
    required this.sessionId,
    required this.questions,
  });
}
