import 'package:calc_master/app/providers.dart';
import 'package:calc_master/core/models/experience_summary.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/level_config.dart';
import 'package:calc_master/core/models/level_progress.dart';
import 'package:calc_master/core/models/practice_mode.dart';
import 'package:calc_master/core/models/practice_result.dart';
import 'package:calc_master/core/models/unlocked_achievement.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/core/services/local_level_service.dart';
import 'package:calc_master/features/achievements/widgets/achievement_unlock_overlay.dart';
import 'package:calc_master/features/practice/endless_mode_page.dart';
import 'package:calc_master/features/practice/free_practice_page.dart';
import 'package:calc_master/features/practice/level_mode_page.dart';
import 'package:calc_master/features/practice/math_engine.dart';
import 'package:calc_master/features/practice/question_runner_controller.dart';
import 'package:calc_master/features/practice/question_runner_page.dart';
import 'package:calc_master/features/results/free_practice_result_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ResultPage extends ConsumerStatefulWidget {
  const ResultPage({
    super.key,
    required this.result,
    required this.profileId,
    this.isHistoryView = false,
    this.repository,
    this.attempts,
    this.gradeLevel,
    this.levelConfig,
    this.levelService,
    this.onLevelComplete,
    this.submissionResponse,
    this.unlockedAchievements = const [],
    this.experience,
    this.engine,
    this.returnToWrongNotebook = false,
  });

  final PracticeResult result;
  final String profileId;
  final bool isHistoryView;
  final PracticeRepository? repository;
  final List<dynamic>? attempts;
  final GradeLevel? gradeLevel;
  final LevelConfig? levelConfig;
  final LocalLevelService? levelService;

  /// 闯关模式完成回调（用于通知父页面更新进度）
  final VoidCallback? onLevelComplete;

  /// 后端提交的响应（包含星星数量、是否解锁下一章等）
  final LevelSubmissionResponse? submissionResponse;
  final List<UnlockedAchievement> unlockedAchievements;
  final ExperienceSummary? experience;
  final MathEngine? engine;
  final bool returnToWrongNotebook;

  @override
  ConsumerState<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends ConsumerState<ResultPage> {
  int? _stars;
  bool _chapterUnlocked = false;
  bool _hasCheckedIn = false;
  List<UnlockedAchievement> _unlockedAchievements = const [];
  bool _achievementOverlayShown = false;
  Map<int, bool>? _starRequirementsMet; // 每个星级是否满足要求
  List<Map<String, dynamic>>? _historyAttempts;
  bool _isLoadingHistoryDetails = false;

  @override
  void initState() {
    super.initState();
    _unlockedAchievements = widget.unlockedAchievements;
    _historyAttempts = widget.attempts
        ?.whereType<Map<String, dynamic>>()
        .toList(growable: false);
    if (widget.isHistoryView) {
      _stars = widget.result.stars;
      if (_historyAttempts == null &&
          widget.repository != null &&
          widget.result.id != null) {
        Future<void>.microtask(_loadHistoryDetails);
      }
      return;
    }
    // 如果是闯关模式且有后端响应，直接使用
    if (widget.submissionResponse != null) {
      final response = widget.submissionResponse!;
      final result = response.result;
      final totalQuestions = result.correctCount + result.wrongCount;
      final accuracy = totalQuestions == 0
          ? 0
          : (result.correctCount / totalQuestions * 100);

      // 计算每个星级的要求是否满足
      final requirementsMet = <int, bool>{};
      for (var star = 1; star <= 3; star++) {
        final rule = response.starRules[star];
        if (rule == null) {
          requirementsMet[star] = false;
          continue;
        }
        bool met = true;
        if (rule.accuracy != null && accuracy < rule.accuracy!) {
          met = false;
        }
        if (rule.timeSeconds != null &&
            result.timeSeconds > rule.timeSeconds!) {
          met = false;
        }
        if (rule.streak != null && result.maxStreak < rule.streak!) {
          met = false;
        }
        if (rule.correctCount != null &&
            result.correctCount < rule.correctCount!) {
          met = false;
        }
        requirementsMet[star] = met;
      }

      setState(() {
        _stars = response.stars;
        _chapterUnlocked = response.chapterUnlocked;
        _unlockedAchievements = response.unlockedAchievements;
        _starRequirementsMet = requirementsMet;
      });
      // 延后到首帧后，避免在 initState/build 期间修改 provider。
      Future<void>.microtask(_updateProgressStore);
      // 通知父页面更新进度
      widget.onLevelComplete?.call();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _refreshCheckInState();
    });
    if (widget.isHistoryView &&
        _historyAttempts == null &&
        widget.repository != null &&
        widget.result.id != null) {
      Future<void>.microtask(_loadHistoryDetails);
    }
    _scheduleAchievementOverlay();
  }

  Future<void> _loadHistoryDetails() async {
    if (_isLoadingHistoryDetails || widget.result.id == null) {
      return;
    }

    setState(() {
      _isLoadingHistoryDetails = true;
    });

    try {
      final detail =
          await widget.repository!.loadResultDetail(widget.profileId, widget.result.id!);
      if (!mounted || detail == null) {
        return;
      }
      setState(() {
        _historyAttempts = detail.attemptDetails;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingHistoryDetails = false;
        });
      }
    }
  }

  /// 更新进度存储（闯关模式）
  void _updateProgressStore() {
    if (widget.submissionResponse == null || widget.levelConfig == null) return;

    final progressStore = ref.read(levelProgressStoreProvider);
    final chapterId = 'ch${widget.levelConfig!.chapterId}';
    final response = widget.submissionResponse!;
    final levelProgress = LevelProgress(
      levelId: widget.levelConfig!.id,
      stars: response.stars,
      bestAccuracy: response.accuracy,
      bestTimeSeconds: response.result.timeSeconds,
      bestStreak: response.result.maxStreak,
      completedAt: DateTime.now(),
      attemptCount: 1,
    );
    progressStore.updateProgress(
        chapterId, widget.levelConfig!.id, levelProgress);
  }

  void _scheduleAchievementOverlay() {
    if (_achievementOverlayShown ||
        widget.isHistoryView ||
        _unlockedAchievements.isEmpty) {
      return;
    }
    _achievementOverlayShown = true;
    Future<void>.delayed(const Duration(milliseconds: 300), () async {
      if (!mounted) {
        return;
      }
      final goAchievements = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AchievementUnlockOverlay(
          achievements: _unlockedAchievements,
        ),
      );
      if (!mounted) {
        return;
      }
      if (goAchievements == true) {
        context.push('/achievements');
      }
    });
  }

  bool get isLevelMode =>
      widget.levelConfig != null || widget.result.mode == PracticeMode.level;

  /// 提交练习结果后，通知首页相关模块刷新签到状态
  void _refreshCheckInState() {
    if (_hasCheckedIn) return;
    _hasCheckedIn = true;
    ref.read(checkInRefreshSignalProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context) {
    final correctCount = isLevelMode && widget.submissionResponse != null
        ? widget.submissionResponse!.result.correctCount
        : widget.result.correctCount;
    final totalCount = isLevelMode && widget.submissionResponse != null
        ? widget.submissionResponse!.result.correctCount +
            widget.submissionResponse!.result.wrongCount
        : widget.result.totalCount;
    final accuracyPercent =
        totalCount == 0 ? 0 : ((correctCount / totalCount) * 100).round();
    final totalTimeMs = widget.result.totalElapsedMs > 0
        ? widget.result.totalElapsedMs
        : widget.attempts?.fold<int>(
            0,
            (sum, a) => sum + ((a['elapsedMs'] as int?) ?? 0),
          );
    final totalTimeSec = ((totalTimeMs != null && totalTimeMs > 0)
            ? totalTimeMs / 1000
            : FreePracticeResultFormatter.totalTimeSeconds(
                widget.result.averageElapsedMs,
                totalCount,
              ))
        .toStringAsFixed(1);
    return Scaffold(
      backgroundColor: const Color(0xFF110B1F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF110B1F),
        foregroundColor: const Color(0xFFC2EF4E),
        elevation: 0,
        title: const Text('练习结果'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => _goHome(),
          ),
        ],
      ),
      body: _buildUnifiedResultBody(
        context,
        correctCount,
        totalCount,
        accuracyPercent,
        totalTimeSec,
      ),
    );
  }

  Widget _buildUnifiedResultBody(
    BuildContext context,
    int correctCount,
    int totalCount,
    int accuracyPercent,
    String totalTimeSec,
  ) {
    final response = widget.submissionResponse;
    final colors = Theme.of(context).colorScheme;
    final earnedStars = _stars ?? widget.result.stars ?? 0;
    final isSubmitting =
        isLevelMode && !widget.isHistoryView && response == null;
    final isFailed = earnedStars == 0;
    final earnedExperience = response?.experience?.gained ??
        widget.experience?.gained ??
        widget.result.gainedExperience;
    final score = response?.score.round() ?? widget.result.score;
    final elapsedSeconds = double.parse(totalTimeSec).round();

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              children: [
                _buildUnifiedHeroCard(
                  context,
                  earnedStars: earnedStars,
                  isSubmitting: isSubmitting,
                  isFailed: isFailed,
                ),
                const SizedBox(height: 16),
                if (isSubmitting)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  _buildUnifiedStatsSection(
                    context,
                    accuracyPercent: accuracyPercent,
                    elapsedSeconds: elapsedSeconds,
                    score: score,
                    earnedExperience: earnedExperience,
                  ),
                  const SizedBox(height: 18),
                  _buildUnifiedDetailsSection(context),
                  if (widget.submissionResponse?.starRules != null) ...[
                    const SizedBox(height: 18),
                    _buildStarRulesCard(
                      colors,
                      elapsedSeconds: elapsedSeconds,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
        if (!isSubmitting && !widget.isHistoryView)
          _buildFixedActionBar(context, isFailed),
      ],
    );
  }

  Widget _buildFixedActionBar(BuildContext context, bool isFailed) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: Color(0xFF110B1F),
        border: Border(
          top: BorderSide(color: Color(0x22444936)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: _buildUnifiedActionButtons(isFailed),
      ),
    );
  }

  Widget _buildUnifiedHeroCard(
    BuildContext context, {
    required int earnedStars,
    required bool isSubmitting,
    required bool isFailed,
  }) {
    final isEndlessMode = widget.result.mode == PracticeMode.endless;
    final title = isLevelMode
        ? (isFailed ? '闯关未过' : '闯关成功')
        : isEndlessMode
            ? '无限模式'
            : '练习结果';
    final subtitle = isLevelMode
        ? (isSubmitting ? '正在结算本关结果' : _buildRefreshedLevelSubhead(isFailed))
        : isEndlessMode
            ? '完成 ${widget.result.correctCount} 题'
            : widget.result.displayTitle;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E182D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x22444936)),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFFE9DEFA),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.0,
                ),
          ),
          const SizedBox(height: 14),
          if (isLevelMode)
            _buildRefreshedStarSection(context, earnedStars)
          else ...[
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFFC2EF4E),
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              isEndlessMode
                  ? '答错或超时即结束'
                  : FreePracticeResultFormatter.headline(
                      FreePracticeResultFormatter.accuracyPercent(
                        widget.result.correctCount,
                        widget.result.totalCount,
                      ),
                    ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFC4C9B0),
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUnifiedStatsSection(
    BuildContext context, {
    required int accuracyPercent,
    required int elapsedSeconds,
    required int score,
    required int? earnedExperience,
  }) {
    final expLabel = earnedExperience != null ? '+$earnedExperience' : '$score';
    final expCaption = earnedExperience != null ? 'XP' : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E182D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x22444936)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatTile(context, '准确率', '$accuracyPercent%'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatTile(
                context, '用时', _formatDurationLabel(elapsedSeconds)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _buildStatTile(
              context,
              earnedExperience != null ? '经验' : '得分',
              expLabel,
              valueColor: const Color(0xFFC2EF4E),
              suffix: expCaption,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnifiedDetailsSection(BuildContext context) {
    final freeAttempts = _historyAttempts ?? widget.attempts;
    final levelResults = widget.submissionResponse?.result.questionResults ??
        const <QuestionResult>[];
    final levelHistoryItems = (freeAttempts ?? const <dynamic>[])
        .asMap()
        .entries
        .map(
          (entry) => _AttemptDetailData(
            index: entry.key + 1,
            expression: (entry.value['expression'] as String?) ?? '',
            userAnswer: '${entry.value['userAnswer'] ?? ''}',
            correctAnswer: '${entry.value['correctAnswer'] ?? ''}',
            isCorrect: (entry.value['isCorrect'] as bool?) ?? false,
          ),
        )
        .toList(growable: false);
    final detailItems = isLevelMode
        ? (levelResults.isNotEmpty
            ? levelResults
                .map(
                  (qr) => _AttemptDetailData(
                    index: qr.index + 1,
                    expression: qr.expression,
                    userAnswer: qr.userAnswer.toString(),
                    correctAnswer: qr.correctAnswer.toString(),
                    isCorrect: qr.isCorrect,
                  ),
                )
                .toList(growable: false)
            : levelHistoryItems)
        : (freeAttempts ?? const <dynamic>[])
            .asMap()
            .entries
            .map(
              (entry) => _AttemptDetailData(
                index: entry.key + 1,
                expression: (entry.value['expression'] as String?) ?? '',
                userAnswer: '${entry.value['userAnswer'] ?? ''}',
                correctAnswer: '${entry.value['correctAnswer'] ?? ''}',
                isCorrect: (entry.value['isCorrect'] as bool?) ?? false,
              ),
            )
            .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            '答题详情',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: const Color(0xFFC4C9B0),
                  letterSpacing: 2.0,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(height: 12),
        if (_isLoadingHistoryDetails)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E182D),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x22444936)),
            ),
            child: Text(
              '正在加载答题详情...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFC4C9B0),
                  ),
            ),
          )
        else if (detailItems.isNotEmpty)
          Column(
            key: const Key('result-attempt-details'),
            children: detailItems
                .map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _buildAttemptRow(context, item),
                    ))
                .toList(growable: false),
          )
        else
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E182D),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x22444936)),
            ),
            child: Text(
              '暂无答题详情',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFC4C9B0),
                  ),
            ),
          ),
      ],
    );
  }

  Widget _buildUnifiedActionButtons(bool isFailed) {
    if (widget.result.mode == PracticeMode.endless) {
      return Row(
        children: [
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: const Color(0xFF2A243A),
                foregroundColor: const Color(0xFFE9DEFA),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _goToPracticeHub,
              child: const Text('返回练习页'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: const Color(0xFFC2EF4E),
                foregroundColor: const Color(0xFF110B1F),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _restartEndlessMode,
              child: const Text('再来一次'),
            ),
          ),
        ],
      );
    }

    if (widget.returnToWrongNotebook) {
      return Row(
        children: [
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: const Color(0xFFC2EF4E),
                foregroundColor: const Color(0xFF110B1F),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _backToWrongNotebook,
              child: const Text('回到错题列表'),
            ),
          ),
        ],
      );
    }

    final secondaryLabel = isLevelMode
        ? (_chapterUnlocked
            ? '进入第${widget.levelConfig!.chapterId + 1}章'
            : (_canGoToNextLevel() && !isFailed ? '继续下一关' : '返回闯关列表'))
        : '返回练习模式';

    final secondaryAction = isLevelMode
        ? (_chapterUnlocked
            ? _goToNextChapter
            : (_canGoToNextLevel() && !isFailed
                ? _goToNextLevel
                : _goToLevelSelect))
        : _goToPracticeHub;

    return Row(
      children: [
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              backgroundColor: const Color(0xFFC2EF4E),
              foregroundColor: const Color(0xFF110B1F),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: isLevelMode ? _goToLevelSelect : _restartFreePractice,
            child: Text(isLevelMode ? '再练一次' : '再来一组'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              backgroundColor: const Color(0xFFC2EF4E),
              foregroundColor: const Color(0xFF110B1F),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: secondaryAction,
            child: Text(secondaryLabel),
          ),
        ),
      ],
    );
  }

  bool _canGoToNextLevel() {
    if (widget.levelConfig == null) return false;
    final currentLevelId = widget.levelConfig!.id;
    final match = RegExp(r'ch(\d+)-l(\d+)').firstMatch(currentLevelId);
    if (match == null) return false;
    final levelNum = int.parse(match.group(2)!);
    return levelNum < 10;
  }

  void _goToNextLevel() async {
    if (widget.levelConfig == null || widget.levelService == null) return;
    final currentLevelId = widget.levelConfig!.id;
    final match = RegExp(r'ch(\d+)-l(\d+)').firstMatch(currentLevelId);
    if (match == null) return;

    final chapterId = int.parse(match.group(1)!);
    final levelNum = int.parse(match.group(2)!);
    final nextLevelId = 'ch$chapterId-l${levelNum + 1}';

    try {
      // 获取下一关配置
      final chapter = await widget.levelService!.getChapter(chapterId);
      final nextLevelConfig = chapter.levels.firstWhere(
        (level) => level.id == nextLevelId,
        orElse: () => throw Exception('下一关不存在'),
      );

      if (!mounted) return;

      // 开始下一关
      final startResponse = await widget.levelService!.startLevel(
        levelId: nextLevelId,
        gradeLevel: widget.gradeLevel?.name ?? 'grade1',
      );

      // 适配题目
      final adaptedQuestions =
          startResponse.questions.map((q) => LevelQuestionAdapter(q)).toList();

      // 直接跳转到下一关答题页面
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => QuestionRunnerPage(
            controller: QuestionRunnerController(
              questions: adaptedQuestions,
              levelConfig: nextLevelConfig,
              sessionId: startResponse.sessionId,
              levelId: nextLevelId,
            ),
            title: nextLevelConfig.name,
            mode: PracticeMode.level,
            repository: widget.repository!,
            profileId: widget.profileId,
            gradeLevel: widget.gradeLevel,
            levelConfig: nextLevelConfig,
            levelService: widget.levelService,
            progressStore: ref.read(levelProgressStoreProvider),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('启动下一关失败：$e')),
      );
    }
  }

  void _goToNextChapter() {
    if (widget.levelConfig == null ||
        widget.repository == null ||
        widget.gradeLevel == null) {
      return;
    }

    final nextChapterId = widget.levelConfig!.chapterId + 1;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LevelModePage(
          repository: widget.repository!,
          profileId: widget.profileId,
          gradeLevel: widget.gradeLevel!,
          initialChapterId: nextChapterId,
        ),
      ),
    );
  }

  void _goToLevelSelect() {
    // 返回到闯关列表页面
    Navigator.of(context).pop();
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _goToPracticeHub() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.go('/home?tab=practice');
    });
  }

  void _backToWrongNotebook() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    _goToPracticeHub();
  }

  void _restartFreePractice() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }

    if (widget.repository == null || widget.gradeLevel == null) {
      _goToPracticeHub();
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => FreePracticePage(
          repository: widget.repository!,
          profileId: widget.profileId,
          gradeLevel: widget.gradeLevel!,
        ),
      ),
    );
  }

  void _restartEndlessMode() {
    if (widget.repository == null ||
        widget.gradeLevel == null ||
        widget.engine == null) {
      _goToPracticeHub();
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => EndlessModePage(
          engine: widget.engine!,
          repository: widget.repository!,
          profileId: widget.profileId,
          gradeLevel: widget.gradeLevel!,
        ),
      ),
    );
  }

  /// 闯关模式统计数据卡片（合并练习表现和答对题数）
  Widget _buildStarRulesCard(
    ColorScheme colors, {
    required int elapsedSeconds,
  }) {
    final response = widget.submissionResponse!;
    final totalQuestions =
        response.result.correctCount + response.result.wrongCount;
    final accuracy = totalQuestions == 0
        ? 0.0
        : response.result.correctCount / totalQuestions * 100;
    final actualSummary =
        _buildOverallRuleActuals(response, accuracy, elapsedSeconds);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E182D),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x22444936)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '星级目标',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFE9DEFA),
                ),
          ),
          const SizedBox(height: 12),
          ...List.generate(3, (idx) {
            final starNum = idx + 1;
            final rule = response.starRules[starNum];
            if (rule == null) return const SizedBox.shrink();

            final isMet = _starRequirementsMet?[starNum] ?? false;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isMet ? const Color(0x262C5A11) : const Color(0xFF241E35),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isMet
                      ? const Color(0x66C2EF4E)
                      : const Color(0x22444936),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.star_rounded,
                    color: isMet
                        ? const Color(0xFFFFC93C)
                        : const Color(0xFF8E937D),
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '$starNum 星：${_buildRuleSummary(rule)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFE9DEFA),
                          ),
                    ),
                  ),
                ],
              ),
            );
          }),
          if (actualSummary.isNotEmpty) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(left: 2),
              child: Text(
                '实际：$actualSummary',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFC4C9B0),
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _buildRefreshedLevelSubhead(bool isFailed) {
    if (isFailed) {
      return '再看一下星级条件，下一次会更稳';
    }
    return '本关表现出色';
  }

  Widget _buildRefreshedStarSection(BuildContext context, int earnedStars) {
    final baseLabelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(
          color: const Color(0xFFC4C9B0),
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (index) {
        final starNumber = index + 1;
        final isActive =
            _starRequirementsMet?[starNumber] ?? starNumber <= earnedStars;
        final iconSize = starNumber == 2 ? 56.0 : 46.0;

        return Padding(
          padding: EdgeInsets.only(
            left: 10,
            right: 10,
            bottom: starNumber == 2 ? 10 : 0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: iconSize + 18,
                height: iconSize + 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? const Color(0x332D273C)
                      : const Color(0xFF2D273C),
                  border: Border.all(
                    color: isActive
                        ? const Color(0xFFC2EF4E)
                        : const Color(0xFF444936),
                    width: 1.5,
                  ),
                  boxShadow: isActive
                      ? const [
                          BoxShadow(
                            color: Color(0x55C2EF4E),
                            blurRadius: 18,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  Icons.star_rounded,
                  size: iconSize,
                  color: isActive
                      ? const Color(0xFFC2EF4E)
                      : const Color(0xFF8E937D),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _buildRefreshedStarLabel(starNumber),
                textAlign: TextAlign.center,
                style: baseLabelStyle?.copyWith(
                  color: starNumber == 2 && isActive
                      ? const Color(0xFFC2EF4E)
                      : baseLabelStyle.color,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  String _buildRefreshedStarLabel(int starNumber) {
    final rule = widget.submissionResponse?.starRules[starNumber];
    if (starNumber == 1) return '成功通关';
    if (rule?.accuracy != null) return '正确率 ≥ ${rule!.accuracy!.round()}%';
    if (rule?.timeSeconds != null) return '用时 < ${rule!.timeSeconds} 秒';
    return '$starNumber 星目标';
  }

  Widget _buildStatTile(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
    String? suffix,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E182D),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x22444936)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: const Color(0xFFC7BFFF),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: valueColor ?? const Color(0xFFE9DEFA),
                        fontWeight: FontWeight.w900,
                      ),
                ),
                if (suffix != null) ...[
                  const SizedBox(width: 3),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 1),
                    child: Text(
                      suffix,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: valueColor ?? const Color(0xFFE9DEFA),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDurationLabel(int seconds) {
    final minutes = seconds ~/ 60;
    final remain = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remain.toString().padLeft(2, '0')}';
  }

  String _buildRuleSummary(StarRule rule) {
    final parts = <String>[];
    if (rule.accuracy != null) parts.add('正确率≥${rule.accuracy}%');
    if (rule.timeSeconds != null) parts.add('用时≤${rule.timeSeconds}秒');
    if (rule.streak != null) parts.add('连击≥${rule.streak}');
    if (rule.correctCount != null) parts.add('答对≥${rule.correctCount}');
    return parts.join('，');
  }

  String _buildOverallRuleActuals(
    LevelSubmissionResponse response,
    double accuracy,
    int elapsedSeconds,
  ) {
    final parts = <String>[];
    final rules = response.starRules.values;
    final hasAccuracy = rules.any((rule) => rule.accuracy != null);
    final hasTime = rules.any((rule) => rule.timeSeconds != null);
    final hasStreak = rules.any((rule) => rule.streak != null);
    final hasCorrectCount = rules.any((rule) => rule.correctCount != null);

    if (hasAccuracy) parts.add('正确率${accuracy.round()}%');
    if (hasTime) parts.add('用时$elapsedSeconds秒');
    if (hasStreak) parts.add('连击${response.result.maxStreak}');
    if (hasCorrectCount) parts.add('答对${response.result.correctCount}');

    return parts.join('，');
  }

  Widget _buildAttemptRow(BuildContext context, _AttemptDetailData item) {
    final isCorrect = item.isCorrect;
    final expressionStyle = Theme.of(context).textTheme.titleSmall?.copyWith(
          color: const Color(0xFFE9DEFA),
          fontWeight: FontWeight.w700,
          height: 1.1,
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E182D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x14444936)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    item.index.toString().padLeft(2, '0'),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0x66C4C9B0),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: expressionStyle,
                      children: isCorrect
                          ? [
                              TextSpan(text: '${item.expression} = '),
                              TextSpan(
                                text: item.userAnswer,
                                style: expressionStyle?.copyWith(
                                  color: const Color(0xFFC2EF4E),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ]
                          : [
                              TextSpan(text: '${item.expression} = '),
                              TextSpan(
                                text: item.userAnswer,
                                style: expressionStyle?.copyWith(
                                  color: const Color(0x66FFB4AB),
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              const TextSpan(text: '  '),
                              TextSpan(
                                text: item.correctAnswer,
                                style: expressionStyle?.copyWith(
                                  color: const Color(0xFFC2EF4E),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (isCorrect)
            const Icon(
              Icons.check_circle,
              size: 20,
              color: Color(0xFFC2EF4E),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '错误',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFFFFB4AB),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.cancel,
                  size: 20,
                  color: Color(0xFFFFB4AB),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _AttemptDetailData {
  const _AttemptDetailData({
    required this.index,
    required this.expression,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
  });

  final int index;
  final String expression;
  final String userAnswer;
  final String correctAnswer;
  final bool isCorrect;
}
