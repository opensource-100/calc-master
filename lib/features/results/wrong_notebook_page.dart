import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/math_operation.dart';
import 'package:calc_master/core/models/practice_mode.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/core/models/wrong_notebook.dart';
import 'package:calc_master/core/services/local_wrong_notebook_service.dart';
import 'package:calc_master/features/practice/question_runner_controller.dart';
import 'package:calc_master/features/practice/question_runner_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';

typedef WrongNotebookSnapshotLoader = Future<WrongNotebookSnapshot> Function();

class WrongNotebookPage extends ConsumerStatefulWidget {
  const WrongNotebookPage({
    super.key,
    this.snapshotLoader,
  });

  final WrongNotebookSnapshotLoader? snapshotLoader;

  @override
  ConsumerState<WrongNotebookPage> createState() => _WrongNotebookPageState();
}

class _WrongNotebookPageState extends ConsumerState<WrongNotebookPage> {
  Future<WrongNotebookSnapshot>? _future;

  @override
  void initState() {
    super.initState();
    _future = widget.snapshotLoader?.call() ??
        LocalWrongNotebookService(
          db: ref.read(localDatabaseProvider),
          profileId: ref.read(profileSessionProvider).activeProfile?.profileId ??
              'unknown',
        ).getWrongNotebook();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return DecoratedBox(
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
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _WrongNotebookTopBar(
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: FutureBuilder<WrongNotebookSnapshot>(
                  future: _future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            '错题本加载失败：${snapshot.error}',
                            style: TextStyle(color: tokens.textPrimary),
                          ),
                        ),
                      );
                    }

                    final data = snapshot.data!;
                    return Column(
                      children: [
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                            children: [
                              _WrongNotebookSummaryCard(
                                totalWrongCount: data.overview.totalWrongCount,
                                conqueredCount: data.overview.conqueredCount,
                              ),
                              const SizedBox(height: 24),
                              for (final section in data.groups) ...[
                                _WrongNotebookSection(section: section),
                                const SizedBox(height: 28),
                              ],
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          child: _WrongNotebookChallengeCard(
                            totalWrongCount: data.overview.totalWrongCount,
                            onStartChallenge: () => _startChallenge(data),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startChallenge(WrongNotebookSnapshot snapshot) {
    if (snapshot.overview.totalWrongCount < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('错题过少，请加强训练哦'),
        ),
      );
      return;
    }

    final activeProfile = ref.read(profileSessionProvider).activeProfile;
    if (activeProfile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('当前没有激活的档案')),
      );
      return;
    }

    final challengeItems = _selectChallengeItems(snapshot);

    Navigator.of(context)
        .push<void>(
          MaterialPageRoute<void>(
            builder: (_) => WrongNotebookChallengePage(
              items: challengeItems,
              repository: ref.read(practiceRepositoryProvider),
              profileId: activeProfile.profileId,
              gradeLevel: activeProfile.gradeLevel,
            ),
          ),
        )
        .then((_) => _reloadSnapshot());
  }

  List<WrongNotebookItem> _selectChallengeItems(
      WrongNotebookSnapshot snapshot) {
    final items = snapshot.groups.expand((group) => group.items).toList();
    items.shuffle(Random());
    return items.take(10).toList(growable: false);
  }

  void _reloadSnapshot() {
    if (!mounted) {
      return;
    }
    setState(() {
      _future = LocalWrongNotebookService(
        db: ref.read(localDatabaseProvider),
        profileId: ref.read(profileSessionProvider).activeProfile?.profileId ??
            'unknown',
      ).getWrongNotebook();
    });
  }
}

class _WrongNotebookTopBar extends StatelessWidget {
  const _WrongNotebookTopBar({
    required this.onBack,
  });

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: tokens.backgroundBase,
        boxShadow: const [
          BoxShadow(
            color: Color(0x146A5FC1),
            blurRadius: 40,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: tokens.accentLime,
          ),
          Text(
            '错题详情',
            style: TextStyle(
              color: tokens.accentLime,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _WrongNotebookSummaryCard extends StatelessWidget {
  const _WrongNotebookSummaryCard({
    required this.totalWrongCount,
    required this.conqueredCount,
  });

  final int totalWrongCount;
  final int conqueredCount;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.panelSurface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x146A5FC1),
            blurRadius: 40,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -6,
            top: -18,
            child: Icon(
              Icons.analytics_outlined,
              size: 112,
              color: tokens.accentPurple.withValues(alpha: 0.12),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '错题本概览',
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _SummaryMetricCard(
                      label: '错题总数',
                      value: '$totalWrongCount',
                      suffix: '题',
                      accentColor: tokens.accentPurple,
                      backgroundColor: tokens.panelSurfaceHighest,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryMetricCard(
                      label: '已攻克',
                      value: '$conqueredCount',
                      suffix: '题',
                      accentColor: tokens.accentLime,
                      backgroundColor:
                          tokens.accentLime.withValues(alpha: 0.08),
                      borderColor: tokens.accentLime.withValues(alpha: 0.18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.label,
    required this.value,
    required this.suffix,
    required this.accentColor,
    required this.backgroundColor,
    this.borderColor,
  });

  final String label;
  final String value;
  final String suffix;
  final Color accentColor;
  final Color backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: accentColor,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(
                  text: ' $suffix',
                  style: TextStyle(
                    color: accentColor.withValues(alpha: 0.76),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WrongNotebookSection extends StatelessWidget {
  const _WrongNotebookSection({
    required this.section,
  });

  final WrongNotebookGroup section;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final accentColor = _accentColorForSection(section.title, tokens);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              section.title,
              style: TextStyle(
                color: tokens.textMuted,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.6,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: tokens.accentPurple.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${section.items.length} 错题',
                style: TextStyle(
                  color: tokens.accentPurple,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (var index = 0; index < section.items.length; index++) ...[
          _WrongQuestionRow(
            item: section.items[index],
            backgroundColor:
                index.isEven ? tokens.panelSurface : tokens.panelSurfaceHighest,
          ),
          if (index != section.items.length - 1) const SizedBox(height: 6),
        ],
      ],
    );
  }
}

Color _accentColorForSection(String title, CalcMasterThemeTokens tokens) {
  if (title.contains('乘法')) {
    return tokens.accentLime;
  }
  if (title.contains('除法')) {
    return tokens.accentPurple;
  }
  if (title.contains('减法')) {
    return const Color(0xFFFFB287);
  }
  return tokens.textMuted;
}

class _WrongQuestionRow extends StatelessWidget {
  const _WrongQuestionRow({
    required this.item,
    required this.backgroundColor,
  });

  final WrongNotebookItem item;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Wrap(
              spacing: 20,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: '${item.expression} = ',
                        style: TextStyle(
                          color: tokens.textPrimary,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      TextSpan(
                        text: item.wrongAnswer,
                        style: const TextStyle(
                          color: Color(0xFFFFB4AB),
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '正确答案',
                      style: TextStyle(
                        color: tokens.textFaint,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      item.correctAnswer,
                      style: TextStyle(
                        color: tokens.accentLime,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WrongNotebookChallengeCard extends StatelessWidget {
  const _WrongNotebookChallengeCard({
    required this.totalWrongCount,
    required this.onStartChallenge,
  });

  final int totalWrongCount;
  final VoidCallback onStartChallenge;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: tokens.panelSurfaceHighest.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: tokens.softBorder.withValues(alpha: 0.2),
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.rocket_launch_rounded,
            size: 42,
            color: tokens.accentPurple,
          ),
          const SizedBox(height: 12),
          Text(
            '准备好清空错题了吗？',
            style: TextStyle(
              color: tokens.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '专注练习你犯错的部分，是掌握数学逻辑的最快途径。',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: tokens.textMuted,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onStartChallenge,
              style: FilledButton.styleFrom(
                backgroundColor: tokens.accentLime,
                foregroundColor: const Color(0xFF273500),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                totalWrongCount >= 10 ? '开启挑战模式' : '错题不足 10 题',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class WrongNotebookChallengePage extends StatefulWidget {
  const WrongNotebookChallengePage({
    super.key,
    required this.items,
    required this.repository,
    required this.profileId,
    required this.gradeLevel,
  });

  final List<WrongNotebookItem> items;
  final PracticeRepository repository;
  final String profileId;
  final GradeLevel gradeLevel;

  @override
  State<WrongNotebookChallengePage> createState() =>
      _WrongNotebookChallengePageState();
}

class _WrongNotebookChallengePageState
    extends State<WrongNotebookChallengePage> {
  @override
  Widget build(BuildContext context) {
    final adaptedQuestions = widget.items
        .map(_WrongNotebookPracticeQuestion.new)
        .toList(growable: false);

    return QuestionRunnerPage(
      controller: QuestionRunnerController(questions: adaptedQuestions),
      title: '错题挑战模式',
      mode: PracticeMode.free,
      repository: widget.repository,
      profileId: widget.profileId,
      gradeLevel: widget.gradeLevel,
      returnToWrongNotebook: true,
    );
  }
}

class _WrongNotebookPracticeQuestion implements IQuestion {
  const _WrongNotebookPracticeQuestion(this.item);

  final WrongNotebookItem item;

  @override
  String get expression => item.expression;

  @override
  MathOperation get operation {
    if (item.expression.contains('×') || item.expression.contains('*')) {
      return MathOperation.multiply;
    }
    if (item.expression.contains('÷') || item.expression.contains('/')) {
      return MathOperation.divide;
    }
    if (item.expression.contains('-') || item.expression.contains('－')) {
      return MathOperation.subtract;
    }
    return MathOperation.add;
  }

  @override
  String? get correctAnswerText => item.correctAnswer;

  @override
  String get inputMode => 'digits';
}
