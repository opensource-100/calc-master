import 'dart:ui';

import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/math_operation.dart';
import 'package:calc_master/core/models/practice_mode.dart';
import 'package:calc_master/core/models/practice_result.dart';
import 'package:calc_master/core/models/question_spec.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/features/practice/math_engine.dart';
import 'package:calc_master/features/practice/practice_mode_app_bar.dart';
import 'package:calc_master/features/practice/question_runner_controller.dart';
import 'package:calc_master/features/practice/question_runner_page.dart';
import 'package:flutter/material.dart';

class EndlessModePage extends StatelessWidget {
  const EndlessModePage({
    super.key,
    required this.engine,
    required this.repository,
    required this.profileId,
    required this.gradeLevel,
  });

  final MathEngine engine;
  final PracticeRepository repository;
  final String profileId;
  final GradeLevel gradeLevel;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final spec = buildEndlessSpecForProgress(gradeLevel, completedCount: 0);

    return Scaffold(
      backgroundColor: tokens.backgroundBase,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tokens.backgroundBase,
              tokens.backgroundDeep,
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 180,
              left: -96,
              child: _BlurOrb(
                color: tokens.accentPurple.withValues(alpha: 0.16),
              ),
            ),
            Positioned(
              right: -104,
              bottom: 180,
              child: _BlurOrb(
                color: tokens.accentLime.withValues(alpha: 0.10),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const PracticeModeAppBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                      child: FutureBuilder<List<PracticeResult>>(
                        future: repository.loadHistory(profileId),
                        builder: (context, snapshot) {
                          final history =
                              snapshot.data ?? const <PracticeResult>[];
                          final endlessBestCompletedCount = history
                              .where(
                                  (item) => item.mode == PracticeMode.endless)
                              .map((item) => item.correctCount)
                              .fold<int?>(null, (best, value) {
                            if (best == null || value > best) {
                              return value;
                            }
                            return best;
                          });

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text.rich(
                                TextSpan(
                                  text: '无限挑战',
                                  children: [
                                    TextSpan(
                                      text: '模式',
                                      style: TextStyle(
                                        color: tokens.accentLime,
                                        shadows: [
                                          BoxShadow(
                                            color: tokens.accentLime.withValues(
                                              alpha: 0.45,
                                            ),
                                            blurRadius: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -1.1,
                                      height: 1.0,
                                      color: tokens.textPrimary,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '挑战极限，一次失误即结束。速度随时间提升。',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: tokens.textMuted,
                                      fontWeight: FontWeight.w600,
                                      height: 1.35,
                                    ),
                              ),
                              const SizedBox(height: 18),
                              _RecordCard(
                                tokens: tokens,
                                completedCount: endlessBestCompletedCount,
                              ),
                              const SizedBox(height: 28),
                              _InfinityStage(tokens: tokens),
                              const SizedBox(height: 14),
                              _ReadyStatus(tokens: tokens),
                              const SizedBox(height: 36),
                              _LaunchButton(
                                onPressed: () {
                                  final rawQuestions = engine.generate(spec);
                                  final adaptedQuestions = rawQuestions
                                      .map((q) => MathQuestionAdapter(q))
                                      .toList();
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => QuestionRunnerPage(
                                        controller: QuestionRunnerController(
                                          questions: adaptedQuestions,
                                          endlessSpec: spec,
                                        ),
                                        title: '无限模式',
                                        mode: PracticeMode.endless,
                                        repository: repository,
                                        profileId: profileId,
                                        gradeLevel: gradeLevel,
                                        engine: engine,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

QuestionSpec buildEndlessSpecForProgress(
  GradeLevel gradeLevel, {
  required int completedCount,
}) {
  final tier = completedCount ~/ 10;

  switch (gradeLevel) {
    case GradeLevel.grade1:
      return QuestionSpec(
        gradeLevel: GradeLevel.grade1,
        operations: const {
          MathOperation.add,
          MathOperation.subtract,
        },
        questionCount: 1,
        maxOperand: switch (tier) {
          0 => 20,
          1 => 30,
          2 => 50,
          _ => 80,
        },
        isTimed: true,
      );
    case GradeLevel.grade2:
      return QuestionSpec(
        gradeLevel: GradeLevel.grade2,
        operations: {
          MathOperation.add,
          MathOperation.subtract,
          if (tier >= 0) MathOperation.multiply,
          if (tier >= 2) MathOperation.divide,
        },
        questionCount: 1,
        maxOperand: switch (tier) {
          0 => 100,
          1 => 150,
          2 => 300,
          _ => 500,
        },
        isTimed: true,
      );
    case GradeLevel.grade3:
    case GradeLevel.grade4:
    case GradeLevel.grade5:
    case GradeLevel.grade6:
    case GradeLevel.unrestricted:
      return QuestionSpec(
        gradeLevel: gradeLevel,
        operations: {
          MathOperation.add,
          MathOperation.subtract,
          MathOperation.multiply,
          MathOperation.divide,
        },
        questionCount: 1,
        maxOperand: switch (tier) {
          0 => _defaultEndlessMaxOperand(gradeLevel),
          1 => (_defaultEndlessMaxOperand(gradeLevel) * 1.5).round(),
          2 => _defaultEndlessMaxOperand(gradeLevel) * 2,
          _ => (_defaultEndlessMaxOperand(gradeLevel) * 2.5).round(),
        },
        isTimed: true,
      );
  }
}

int _defaultEndlessMaxOperand(GradeLevel gradeLevel) {
  switch (gradeLevel) {
    case GradeLevel.grade3:
    case GradeLevel.grade4:
      return 1000;
    case GradeLevel.grade5:
    case GradeLevel.grade6:
    case GradeLevel.unrestricted:
      return 10000;
    case GradeLevel.grade1:
      return 20;
    case GradeLevel.grade2:
      return 100;
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.tokens,
    required this.completedCount,
  });

  final CalcMasterThemeTokens tokens;
  final int? completedCount;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.panelSurface.withValues(alpha: 0.76),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: tokens.textFaint.withValues(alpha: 0.16),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0x3393000A),
                  borderRadius: BorderRadius.circular(4),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.sentiment_very_dissatisfied_rounded,
                  color: Color(0xFFFFB4AB),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '最高纪录',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: tokens.textMuted,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        completedCount?.toString() ?? '暂无',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: tokens.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  height: 1.0,
                                ),
                      ),
                      if (completedCount != null) ...[
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            '题',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: tokens.textMuted,
                                      fontWeight: FontWeight.w700,
                                    ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfinityStage extends StatelessWidget {
  const _InfinityStage({required this.tokens});

  final CalcMasterThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 180,
        height: 124,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: 0.26,
              child: Container(
                width: 160,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: tokens.accentPurple.withValues(alpha: 0.14),
                    width: 1,
                  ),
                ),
              ),
            ),
            Text(
              '∞',
              style: TextStyle(
                fontSize: 88,
                fontWeight: FontWeight.w700,
                color: tokens.accentLime,
                height: 0.9,
                shadows: [
                  BoxShadow(
                    color: tokens.accentLime.withValues(alpha: 0.42),
                    blurRadius: 20,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadyStatus extends StatelessWidget {
  const _ReadyStatus({required this.tokens});

  final CalcMasterThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 16,
              color: tokens.accentLime,
            ),
            const SizedBox(width: 6),
            Text(
              '准备好接受挑战吗？',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LaunchButton extends StatelessWidget {
  const _LaunchButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          boxShadow: [
            BoxShadow(
              color: tokens.accentLime.withValues(alpha: 0.18),
              blurRadius: 22,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: tokens.accentLime,
            foregroundColor: const Color(0xFF110B1F),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            textStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: const Color(0xFF110B1F),
                  fontWeight: FontWeight.w700,
                ),
            elevation: 0,
          ).copyWith(
            overlayColor: WidgetStatePropertyAll(
              const Color(0xFF110B1F).withValues(alpha: 0.08),
            ),
          ),
          onPressed: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('进入模拟'),
              SizedBox(width: 10),
              Icon(
                Icons.arrow_forward_rounded,
                size: 22,
                color: Color(0xFF110B1F),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlurOrb extends StatelessWidget {
  const _BlurOrb({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: 220,
        height: 220,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
