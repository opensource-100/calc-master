import 'package:calc_master/core/models/level_config.dart';
import 'package:calc_master/core/models/level_question.dart';
import 'package:calc_master/core/models/math_operation.dart';
import 'package:calc_master/core/models/math_question.dart';
import 'package:calc_master/core/models/practice_attempt.dart';
import 'package:calc_master/core/models/question_spec.dart';

/// 通用问题接口
abstract class IQuestion {
  String get expression;
  MathOperation get operation;
  String? get correctAnswerText;
  String get inputMode;
}

/// MathQuestion 适配器
class MathQuestionAdapter implements IQuestion {
  final MathQuestion question;
  MathQuestionAdapter(this.question);

  @override
  String get expression => question.expression;

  @override
  MathOperation get operation => question.operation;

  @override
  String? get correctAnswerText => question.answer.toString();

  @override
  String get inputMode => 'digits';
}

/// LevelQuestion 适配器 (用于闯关模式)
class LevelQuestionAdapter implements IQuestion {
  final LevelQuestion question;
  LevelQuestionAdapter(this.question);

  @override
  String get expression => question.expression;

  @override
  MathOperation get operation => _mapOperationString(question.operation);

  @override
  String? get correctAnswerText => question.answerText;

  @override
  String get inputMode => question.inputMode;

  MathOperation _mapOperationString(String op) {
    switch (op) {
      case 'add':
        return MathOperation.add;
      case 'subtract':
        return MathOperation.subtract;
      case 'multiply':
        return MathOperation.multiply;
      case 'divide':
        return MathOperation.divide;
      default:
        return MathOperation.add;
    }
  }
}

class QuestionRunnerController {
  QuestionRunnerController({
    required this.questions,
    this.levelConfig,
    this.sessionId,
    this.levelId,
    this.endlessSpec,
  });

  final List<IQuestion> questions;
  final LevelConfig? levelConfig;
  final String? sessionId;
  final String? levelId;
  final QuestionSpec? endlessSpec;
  final List<PracticeAttempt> attempts = <PracticeAttempt>[];
  final List<LevelAnswer> answers = <LevelAnswer>[];
  int _index = 0;
  int _currentStreak = 0;
  int _maxStreak = 0;
  int _wrongCount = 0;
  bool _failed = false;
  DateTime? _startTime;

  int get totalQuestions => questions.length;
  int get currentIndex => _index;
  bool get isFinished => isFailed || _index >= questions.length;
  bool get isFailed => _failed;
  bool get isEndlessMode => endlessSpec != null;
  IQuestion? get currentQuestion => isFinished ? null : questions[_index];

  /// 当前连击数
  int get currentStreak => _currentStreak;

  /// 最大连击数
  int get maxStreak => _maxStreak;

  /// 错误数量
  int get wrongCount => _wrongCount;

  /// 正确数量
  int get correctCount => attempts.where((a) => a.isCorrect).length;

  /// 是否应该立即失败（一错即败模式）
  bool get shouldFailImmediately =>
      levelConfig?.conditions.failOnFirstWrong == true && _wrongCount > 0;

  /// 是否是连击模式
  bool get isStreakMode => levelConfig?.type == LevelType.streak;

  /// 开始练习
  void start() {
    _startTime = DateTime.now();
  }

  /// 获取已用时间（秒）
  int get elapsedSeconds =>
      _startTime != null ? DateTime.now().difference(_startTime!).inSeconds : 0;

  void submitAnswer(String rawAnswer,
      {required int elapsedMs, String? correctAnswerText}) {
    if (isFinished) {
      return;
    }

    final question = questions[_index];
    final resolvedCorrectAnswer =
        correctAnswerText ?? question.correctAnswerText;
    final normalizedAnswer = rawAnswer.trim();
    final isCorrect = resolvedCorrectAnswer != null &&
        normalizedAnswer == resolvedCorrectAnswer.trim();

    // 更新连击（仅用于本地模式显示）
    if (isCorrect) {
      _currentStreak++;
      _maxStreak = _maxStreak > _currentStreak ? _maxStreak : _currentStreak;
    } else {
      _currentStreak = 0;
      _wrongCount++;

      // 检查是否应该立即失败
      if (shouldFailImmediately) {
        _failed = true;
      }
    }

    attempts.add(
      PracticeAttempt(
        operation: question.operation,
        isCorrect: isCorrect,
        elapsedMs: elapsedMs,
        expression: question.expression,
        userAnswer: rawAnswer,
        correctAnswer: resolvedCorrectAnswer,
      ),
    );

    // 闯关模式才记录 LevelAnswer
    if (sessionId != null && levelId != null) {
      answers.add(
        LevelAnswer(
          questionIndex: _index,
          userAnswer: normalizedAnswer,
          elapsedMs: elapsedMs,
        ),
      );
    }

    _index += 1;
  }

  void appendQuestion(IQuestion question) {
    questions.add(question);
  }
}
