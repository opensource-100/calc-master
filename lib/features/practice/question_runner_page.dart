import 'dart:async';

import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/level_config.dart';
import 'package:calc_master/core/models/practice_mode.dart';
import 'package:calc_master/core/models/practice_result.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/core/services/local_level_service.dart';
import 'package:calc_master/core/storage/level_progress_store.dart';
import 'package:calc_master/features/practice/math_engine.dart';
import 'package:calc_master/features/practice/endless_mode_page.dart';
import 'package:calc_master/features/practice/question_runner_controller.dart';
import 'package:calc_master/features/results/result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class QuestionRunnerPage extends StatefulWidget {
  const QuestionRunnerPage({
    super.key,
    required this.controller,
    required this.title,
    required this.mode,
    required this.repository,
    required this.profileId,
    this.gradeLevel,
    this.levelConfig,
    this.levelService,
    this.progressStore,
    this.onLevelComplete,
    this.engine,
    this.returnToWrongNotebook = false,
  });

  final QuestionRunnerController controller;
  final String title;
  final PracticeMode mode;
  final PracticeRepository repository;
  final String profileId;
  final GradeLevel? gradeLevel;
  final LevelConfig? levelConfig;
  final LocalLevelService? levelService;
  final LevelProgressStore? progressStore;

  /// 闯关模式完成回调（用于通知父页面更新进度）
  final VoidCallback? onLevelComplete;
  final MathEngine? engine;
  final bool returnToWrongNotebook;

  @override
  State<QuestionRunnerPage> createState() => _QuestionRunnerPageState();
}

class _QuestionRunnerPageState extends State<QuestionRunnerPage> {
  static const Map<GradeLevel, int> _endlessTimeoutSecondsByGrade = {
    GradeLevel.grade1: 12,
    GradeLevel.grade2: 10,
    GradeLevel.grade3: 8,
    GradeLevel.grade4: 8,
    GradeLevel.grade5: 7,
    GradeLevel.grade6: 7,
    GradeLevel.unrestricted: 6,
  };

  String _answer = '';
  int _answeredCount = 0;
  int _totalQuestions = 0;
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timerTicker;
  bool _isSubmitting = false;
  int _lastElapsedMs = 0; // 上一题提交时的累计时间
  int _questionStartElapsedMs = 0;

  @override
  void initState() {
    super.initState();
    _totalQuestions = widget.controller.totalQuestions;
    widget.controller.start();
    _stopwatch.start();
    _timerTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        return;
      }
      _checkEndlessTimeout();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timerTicker?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  /// 提交本地计算结果（闯关模式）
  Future<void> _submitToBackend() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
    });

    try {
      final result = PracticeResult.fromAttempts(
        mode: widget.mode,
        attempts: widget.controller.attempts,
        title: widget.title,
        completedAt: DateTime.now(),
        attemptDetails: _buildAttemptDetailsForResult(),
      );

      final saveResponse =
          await widget.repository.saveResult(widget.profileId, result);

      if (!mounted) return;

      final attemptsData = widget.controller.attempts
          .map(
            (attempt) => {
              'expression': attempt.expression ?? '',
              'userAnswer': attempt.userAnswer ?? '',
              'correctAnswer': attempt.correctAnswer ?? '',
              'isCorrect': attempt.isCorrect,
              'elapsedMs': attempt.elapsedMs,
            },
          )
          .toList();

      if (!context.mounted) {
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultPage(
            result: result,
            profileId: widget.profileId,
            repository: widget.repository,
            attempts: attemptsData,
            levelConfig: widget.levelConfig,
            gradeLevel: widget.gradeLevel,
            unlockedAchievements: saveResponse.unlockedAchievements,
            experience: saveResponse.experience,
            engine: widget.engine,
            returnToWrongNotebook: widget.returnToWrongNotebook,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('提交失败：$e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.controller.currentQuestion;
    final tokens = calcMasterTokens(context);
    final progress =
        _totalQuestions > 0 ? _answeredCount / _totalQuestions : 0.0;
    final timerText = _formatTime(_stopwatch.elapsedMilliseconds);
    final currentQuestionIndex = widget.mode == PracticeMode.endless
        ? _answeredCount
        : (_answeredCount + 1)
            .clamp(1, _totalQuestions == 0 ? 1 : _totalQuestions);
    final inputMode = question?.inputMode ?? 'digits';
    final headerModeLabel =
        widget.mode == PracticeMode.level && widget.levelConfig != null
            ? _buildLevelHeaderLabel(widget.levelConfig!)
            : null;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: tokens.backgroundDeep,
      ),
      child: Scaffold(
        backgroundColor: tokens.backgroundDeep,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                tokens.backgroundDeep,
                Color.lerp(tokens.backgroundDeep, tokens.backgroundBase, 0.12)!,
                tokens.backgroundDeep.withValues(alpha: 0.98),
              ],
              stops: const [0, 0.58, 1],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(child: _QuestionGlowBackground()),
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    _DoCalcHeader(
                      modeLabel: headerModeLabel,
                      title: '家庭口算',
                      timerText: timerText,
                      onClose: () => Navigator.of(context).maybePop(),
                    ),
                    _DoCalcProgressBar(progress: progress),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 18, 24, 12),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 560),
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                const SizedBox(height: 8),
                                _QuestionProgressLabel(
                                  currentIndex: currentQuestionIndex,
                                  totalCount:
                                      widget.mode == PracticeMode.endless
                                          ? null
                                          : _totalQuestions,
                                ),
                                const SizedBox(height: 20),
                                Expanded(
                                  child: Center(
                                    child: _QuestionStage(
                                      questionExpression: question?.expression,
                                      answerText: _answer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    _DoCalcKeyboardSheet(
                      answer: _answer,
                      inputMode: inputMode,
                      isSubmitting: _isSubmitting,
                      onKeyPressed: _onNumberPressed,
                      onDeletePressed: _onDeletePressed,
                      onSubmit: () {
                        _submit();
                      },
                    ),
                  ],
                ),
              ),
              if (_isSubmitting)
                Positioned.fill(
                  child: ColoredBox(
                    color: Color(0xCC110B1F),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color:
                              tokens.panelSurfaceHigh.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: tokens.softBorder.withValues(alpha: 0.24),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: tokens.accentLime,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              '正在提交本关成绩...',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    color: tokens.textPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(int milliseconds) {
    final totalSeconds = milliseconds ~/ 1000;
    final minutes = totalSeconds ~/ 60;
    final remainingSeconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  void _onNumberPressed(String value) {
    setState(() {
      _answer += value;
    });
  }

  void _onDeletePressed() {
    setState(() {
      if (_answer.isNotEmpty) {
        _answer = _answer.substring(0, _answer.length - 1);
      }
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting || _answer.isEmpty) {
      return;
    }

    final currentElapsed = _stopwatch.elapsedMilliseconds;
    final questionElapsedMs = currentElapsed - _lastElapsedMs;
    _lastElapsedMs = currentElapsed;

    widget.controller.submitAnswer(
      _answer,
      elapsedMs: questionElapsedMs,
      correctAnswerText: widget.controller.currentQuestion?.correctAnswerText,
    );

    if (widget.mode == PracticeMode.endless &&
        widget.controller.attempts.isNotEmpty &&
        widget.controller.attempts.last.isCorrect &&
        widget.engine != null &&
        widget.controller.endlessSpec != null &&
        widget.gradeLevel != null) {
      final nextSpec = buildEndlessSpecForProgress(
        widget.gradeLevel!,
        completedCount: widget.controller.correctCount,
      );
      final nextQuestion = widget.engine!.generate(nextSpec).first;
      widget.controller.appendQuestion(MathQuestionAdapter(nextQuestion));
      _totalQuestions = widget.controller.totalQuestions;
      _questionStartElapsedMs = currentElapsed;
    }

    setState(() {
      _answeredCount++;
      _answer = '';
    });

    if (!mounted) {
      return;
    }

    if (widget.controller.isFinished) {
      if (widget.mode == PracticeMode.level &&
          widget.levelService != null &&
          widget.controller.sessionId != null &&
          widget.controller.levelId != null) {
        _submitToBackend();
        return;
      }

      setState(() {
        _isSubmitting = true;
      });

      final result = PracticeResult.fromAttempts(
        mode: widget.mode,
        attempts: widget.controller.attempts,
        title: widget.title,
        completedAt: DateTime.now(),
        attemptDetails: _buildAttemptDetailsForResult(),
      );

      try {
        final navigator = Navigator.of(context);
        final saveResponse =
            await widget.repository.saveResult(widget.profileId, result);
        if (!mounted) {
          return;
        }

        final attemptsData = _buildAttemptDetailsForResult() ??
            widget.controller.attempts
                .map(
                  (attempt) => {
                    'expression': attempt.expression ?? '',
                    'userAnswer': attempt.userAnswer ?? '',
                    'correctAnswer': attempt.correctAnswer ?? '',
                    'isCorrect': attempt.isCorrect,
                    'elapsedMs': attempt.elapsedMs,
                  },
                )
                .toList();

        navigator.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ResultPage(
              result: result,
              profileId: widget.profileId,
              repository: widget.repository,
              attempts: attemptsData,
              levelConfig: widget.levelConfig,
              levelService: widget.levelService,
              gradeLevel: widget.gradeLevel,
              unlockedAchievements: saveResponse.unlockedAchievements,
              experience: saveResponse.experience,
              engine: widget.engine,
              returnToWrongNotebook: widget.returnToWrongNotebook,
            ),
          ),
        );
      } catch (e) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('提交失败：$e')),
        );
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  List<Map<String, dynamic>>? _buildAttemptDetailsForResult() {
    if (widget.mode != PracticeMode.endless) {
      return null;
    }

    final failedAttempt = widget.controller.attempts.where((a) => !a.isCorrect);
    if (failedAttempt.isEmpty) {
      return const <Map<String, dynamic>>[];
    }

    final attempt = failedAttempt.last;
    return [
      <String, dynamic>{
        'expression': attempt.expression ?? '',
        'userAnswer': attempt.userAnswer ?? '',
        'correctAnswer': attempt.correctAnswer ?? '',
        'isCorrect': attempt.isCorrect,
        'elapsedMs': attempt.elapsedMs,
      },
    ];
  }

  void _checkEndlessTimeout() {
    if (widget.mode != PracticeMode.endless ||
        _isSubmitting ||
        widget.controller.isFinished ||
        widget.gradeLevel == null) {
      return;
    }

    final timeoutSeconds =
        _endlessTimeoutSecondsByGrade[widget.gradeLevel!] ?? 8;
    final elapsedForCurrentQuestion =
        _stopwatch.elapsedMilliseconds - _questionStartElapsedMs;
    if (elapsedForCurrentQuestion < timeoutSeconds * 1000) {
      return;
    }

    _answer = '超时';
    _submit();
  }

  String _buildLevelHeaderLabel(LevelConfig levelConfig) {
    final levelMatch = RegExp(r'l(\d+)$').firstMatch(levelConfig.id);
    final levelNumber = int.tryParse(levelMatch?.group(1) ?? '');
    final levelPrefix = levelNumber != null ? '第$levelNumber关 - ' : '';
    return '第${levelConfig.chapterId}章 $levelPrefix${levelConfig.name}';
  }
}

class _DoCalcHeader extends StatelessWidget {
  const _DoCalcHeader({
    required this.modeLabel,
    required this.title,
    required this.timerText,
    required this.onClose,
  });

  final String? modeLabel;
  final String title;
  final String timerText;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      decoration: BoxDecoration(
        color: tokens.panelSurface.withValues(alpha: 0.82),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.04)),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(
          children: [
            _HeaderCloseButton(onPressed: onClose),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (modeLabel != null && modeLabel!.isNotEmpty) ...[
                  Text(
                    modeLabel!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: tokens.textFaint,
                          letterSpacing: 0.15,
                        ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: tokens.accentLime,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                ),
              ],
            ),
            const Spacer(),
            _TimerChip(timerText: timerText),
          ],
        ),
      ),
    );
  }
}

class _HeaderCloseButton extends StatelessWidget {
  const _HeaderCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(tokens.radiusStandard),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(tokens.radiusStandard),
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.panelSurfaceHigh.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(tokens.radiusStandard),
          ),
          child: Icon(
            Icons.close,
            size: 18,
            color: tokens.textMuted,
          ),
        ),
      ),
    );
  }
}

class _TimerChip extends StatelessWidget {
  const _TimerChip({required this.timerText});

  final String timerText;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: tokens.panelSurfaceHigh,
        borderRadius: BorderRadius.circular(tokens.radiusStandard),
        border: Border.all(color: tokens.accentLime.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: tokens.accentLime.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_rounded, size: 15, color: tokens.accentLime),
          const SizedBox(width: 6),
          Text(
            timerText,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: tokens.accentLime,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                ),
          ),
        ],
      ),
    );
  }
}

class _DoCalcProgressBar extends StatelessWidget {
  const _DoCalcProgressBar({
    required this.progress,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final safeProgress = progress.clamp(0.0, 1.0);

    return SizedBox(
      height: 4,
      child: Stack(
        children: [
          Container(color: tokens.panelSurfaceHigh),
          FractionallySizedBox(
            widthFactor: safeProgress,
            child: Container(
              decoration: BoxDecoration(
                color: tokens.accentLime,
                boxShadow: [
                  BoxShadow(
                    color: tokens.accentLime.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionStage extends StatelessWidget {
  const _QuestionStage({
    required this.questionExpression,
    required this.answerText,
  });

  final String? questionExpression;
  final String answerText;

  @override
  Widget build(BuildContext context) {
    final expression =
        questionExpression?.replaceFirst(RegExp(r'\s*=\s*$'), '').trim();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: expression == null || expression.isEmpty
          ? const SizedBox.shrink()
          : Wrap(
              key: ValueKey(expression),
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 14,
              runSpacing: 14,
              children: [
                _MathExpressionToken(text: expression),
                _MathToken(text: '=', isAccent: true),
                _AnswerBox(answerText: answerText),
              ],
            ),
    );
  }
}

class _QuestionProgressLabel extends StatelessWidget {
  const _QuestionProgressLabel({
    required this.currentIndex,
    required this.totalCount,
  });

  final int currentIndex;
  final int? totalCount;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: tokens.accentLime,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: tokens.accentLime.withValues(alpha: 0.45),
                blurRadius: 12,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          totalCount == null
              ? '已完成 $currentIndex 题'
              : '第 $currentIndex / $totalCount 题',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: tokens.textFaint,
                letterSpacing: 0.25,
              ),
        ),
      ],
    );
  }
}

class _MathToken extends StatelessWidget {
  const _MathToken({
    required this.text,
    required this.isAccent,
  });

  final String text;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
            color: isAccent ? const Color(0xFFD5CCFF) : Colors.white,
            fontFeatures: const [FontFeature.tabularFigures()],
            fontWeight: FontWeight.w900,
            letterSpacing: -1.2,
            fontSize: 58,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 18,
              ),
            ],
          ),
    );
  }
}

class _MathExpressionToken extends StatelessWidget {
  const _MathExpressionToken({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 280),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()],
              fontWeight: FontWeight.w900,
              letterSpacing: -1.2,
              fontSize: 48,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 18,
                ),
              ],
            ),
      ),
    );
  }
}

class _AnswerBox extends StatelessWidget {
  const _AnswerBox({required this.answerText});

  final String answerText;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return Container(
      constraints:
          const BoxConstraints(minWidth: 120, maxWidth: 160, minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: tokens.panelSurfaceHighest,
        borderRadius: BorderRadius.circular(tokens.radiusComfortable),
        border: Border.all(
            color: tokens.accentPurple.withValues(alpha: 0.20), width: 2),
        boxShadow: [
          BoxShadow(
            color: tokens.accentPurple.withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            answerText.isEmpty ? ' ' : answerText,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: tokens.accentLime,
                  fontWeight: FontWeight.w900,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  height: 1.0,
                  fontSize: 44,
                ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 4,
            width: double.infinity,
            decoration: BoxDecoration(
              color: tokens.accentLime.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoCalcKeyboardSheet extends StatelessWidget {
  const _DoCalcKeyboardSheet({
    required this.answer,
    required this.inputMode,
    required this.isSubmitting,
    required this.onKeyPressed,
    required this.onDeletePressed,
    required this.onSubmit,
  });

  final String answer;
  final String inputMode;
  final bool isSubmitting;
  final ValueChanged<String> onKeyPressed;
  final VoidCallback onDeletePressed;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final rows = _keyboardRowsFor(inputMode);

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: tokens.backgroundDeep.withValues(alpha: 0.88),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.04)),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final row in rows) ...[
                    _KeyboardRow(
                      items: row,
                      answer: answer,
                      isSubmitting: isSubmitting,
                      onKeyPressed: onKeyPressed,
                      onDeletePressed: onDeletePressed,
                      onSubmit: onSubmit,
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<List<_KeyboardItem>> _keyboardRowsFor(String mode) {
    const baseRows = <List<_KeyboardItem>>[
      [
        _KeyboardItem.key('1'),
        _KeyboardItem.key('2'),
        _KeyboardItem.key('3'),
      ],
      [
        _KeyboardItem.key('4'),
        _KeyboardItem.key('5'),
        _KeyboardItem.key('6'),
      ],
      [
        _KeyboardItem.key('7'),
        _KeyboardItem.key('8'),
        _KeyboardItem.key('9'),
      ],
    ];

    switch (mode) {
      case 'digits_decimal':
        return [
          ...baseRows,
          const [
            _KeyboardItem.key('.'),
            _KeyboardItem.key('0'),
            _KeyboardItem.delete()
          ],
          const [_KeyboardItem.submit()],
        ];
      case 'digits_fraction':
        return [
          ...baseRows,
          const [
            _KeyboardItem.key('/'),
            _KeyboardItem.key('0'),
            _KeyboardItem.delete()
          ],
          const [_KeyboardItem.submit()],
        ];
      case 'digits_decimal_fraction':
        return [
          ...baseRows,
          const [
            _KeyboardItem.key('.'),
            _KeyboardItem.key('/'),
            _KeyboardItem.delete()
          ],
          const [_KeyboardItem.key('0'), _KeyboardItem.submit()],
        ];
      case 'digits_decimal_fraction_percent':
        return [
          ...baseRows,
          const [
            _KeyboardItem.key('.'),
            _KeyboardItem.key('/'),
            _KeyboardItem.key('%')
          ],
          const [_KeyboardItem.key('0'), _KeyboardItem.delete()],
          const [_KeyboardItem.submit()],
        ];
      case 'digits_decimal_fraction_percent_negative':
        return [
          ...baseRows,
          const [
            _KeyboardItem.key('.'),
            _KeyboardItem.key('/'),
            _KeyboardItem.key('%')
          ],
          const [
            _KeyboardItem.key('-'),
            _KeyboardItem.key('0'),
            _KeyboardItem.delete()
          ],
          const [_KeyboardItem.submit()],
        ];
      case 'digits_negative':
        return [
          ...baseRows,
          const [
            _KeyboardItem.key('-'),
            _KeyboardItem.key('0'),
            _KeyboardItem.delete()
          ],
          const [_KeyboardItem.submit()],
        ];
      case 'digits_remainder':
        return [
          ...baseRows,
          const [
            _KeyboardItem.key('余'),
            _KeyboardItem.key('0'),
            _KeyboardItem.delete()
          ],
          const [_KeyboardItem.submit()],
        ];
      case 'digits':
      default:
        return [
          ...baseRows,
          const [
            _KeyboardItem.delete(),
            _KeyboardItem.key('0'),
            _KeyboardItem.submit()
          ],
        ];
    }
  }
}

class _KeyboardRow extends StatelessWidget {
  const _KeyboardRow({
    required this.items,
    required this.answer,
    required this.isSubmitting,
    required this.onKeyPressed,
    required this.onDeletePressed,
    required this.onSubmit,
  });

  final List<_KeyboardItem> items;
  final String answer;
  final bool isSubmitting;
  final ValueChanged<String> onKeyPressed;
  final VoidCallback onDeletePressed;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < items.length; index++) ...[
          Expanded(child: _buildItem(items[index])),
          if (index < items.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }

  Widget _buildItem(_KeyboardItem item) {
    switch (item.type) {
      case _KeyboardItemType.key:
        return _KeyboardKey(
          label: item.label!,
          isMuted: item.label == '0',
          onPressed: () => onKeyPressed(item.label!),
        );
      case _KeyboardItemType.delete:
        return _KeyboardDeleteKey(onPressed: onDeletePressed);
      case _KeyboardItemType.submit:
        return _KeyboardConfirmKey(
          answer: answer,
          isSubmitting: isSubmitting,
          onPressed: onSubmit,
        );
    }
  }
}

enum _KeyboardItemType { key, delete, submit }

class _KeyboardItem {
  const _KeyboardItem.key(this.label) : type = _KeyboardItemType.key;
  const _KeyboardItem.delete()
      : type = _KeyboardItemType.delete,
        label = null;
  const _KeyboardItem.submit()
      : type = _KeyboardItemType.submit,
        label = null;

  final _KeyboardItemType type;
  final String? label;
}

class _QuestionGlowBackground extends StatelessWidget {
  const _QuestionGlowBackground();

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -90,
            child: _GlowOrb(
              size: 260,
              color: tokens.accentPurple.withValues(alpha: 0.055),
            ),
          ),
          Positioned(
            bottom: -128,
            left: -128,
            child: _GlowOrb(
              key: const ValueKey('question-bottom-glow-orb'),
              size: 320,
              color: tokens.accentLime.withValues(alpha: 0.08),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    super.key,
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            radius: 0.72,
            colors: [
              color,
              color.withValues(alpha: 0),
            ],
            stops: const [0, 1],
          ),
        ),
      ),
    );
  }
}

class _KeyboardKey extends StatelessWidget {
  const _KeyboardKey({
    required this.label,
    required this.onPressed,
    this.isMuted = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isMuted;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final buttonColor = isMuted ? tokens.panelSurface : tokens.panelSurfaceHigh;

    return _KeyboardButtonFrame(
      backgroundColor: buttonColor,
      onPressed: onPressed,
      child: Center(
        child: Text(
          label,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: tokens.textPrimary,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _KeyboardDeleteKey extends StatelessWidget {
  const _KeyboardDeleteKey({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return _KeyboardButtonFrame(
      backgroundColor: tokens.panelSurface.withValues(alpha: 0.72),
      onPressed: onPressed,
      child: Icon(
        Icons.backspace_outlined,
        size: 22,
        color: tokens.accentCoral.withValues(alpha: 0.88),
      ),
    );
  }
}

class _KeyboardConfirmKey extends StatelessWidget {
  const _KeyboardConfirmKey({
    required this.answer,
    required this.isSubmitting,
    required this.onPressed,
  });

  final String answer;
  final bool isSubmitting;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return _KeyboardButtonFrame(
      backgroundColor: tokens.accentLime,
      shadowColor: tokens.accentLime.withValues(alpha: 0.22),
      onPressed: answer.isEmpty || isSubmitting ? null : onPressed,
      child: Icon(
        isSubmitting ? Icons.hourglass_top_rounded : Icons.check_rounded,
        size: 24,
        color: const Color(0xFF151F00),
      ),
    );
  }
}

class _KeyboardButtonFrame extends StatelessWidget {
  const _KeyboardButtonFrame({
    required this.backgroundColor,
    required this.onPressed,
    required this.child,
    this.shadowColor,
  });

  final Color backgroundColor;
  final VoidCallback? onPressed;
  final Widget child;
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final enabled = onPressed != null;
    final effectiveShadowColor =
        shadowColor ?? Colors.black.withValues(alpha: 0.2);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(tokens.radiusStandard),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          height: 60,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(tokens.radiusStandard),
            border: Border.all(
              color: Colors.white.withValues(alpha: enabled ? 0.05 : 0.02),
            ),
            boxShadow: [
              BoxShadow(
                color: effectiveShadowColor,
                blurRadius: enabled ? 12 : 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Opacity(
            opacity: enabled ? 1.0 : 0.72,
            child: child,
          ),
        ),
      ),
    );
  }
}
