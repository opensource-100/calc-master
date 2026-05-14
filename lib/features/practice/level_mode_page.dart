import 'dart:math' as math;

import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/level_config.dart';
import 'package:calc_master/core/models/level_progress.dart';
import 'package:calc_master/core/models/practice_mode.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/core/services/local_level_service.dart';
import 'package:calc_master/core/utils/loop_guard.dart';
import 'package:calc_master/features/practice/practice_mode_app_bar.dart';
import 'package:calc_master/features/practice/question_runner_controller.dart';
import 'package:calc_master/features/practice/question_runner_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const levelModeChallengePromptPool = [
  '15s 倒计时开始前，先热热手。',
  '这一关拼速度，也拼稳定发挥。',
  '准备冲刺 15s 节奏关。',
  '抓紧时间，看看这次能连对几题。',
  '小心陷阱题，15s 内稳稳拿下。',
  '开局即冲刺，试试刷新这一关成绩。',
  '盯紧题目节奏，挑战这组 15s 题。',
  '保持专注，这一关很适合打连击。',
  '节奏拉满，15s 内别让自己掉线。',
  '手速和心算都在线，马上开闯。',
  '这一关不长，正适合狠狠干脆利落。',
  '准备开答，看看能不能一口气全对。',
  '别急着抢答，稳住节奏更容易通关。',
  '15s 很短，专注一下就能冲过去。',
  '下一颗星，就看这一关的发挥。',
  '题目已经排好队，开始你的 15s 挑战。',
];

class LevelModePage extends ConsumerStatefulWidget {
  const LevelModePage({
    super.key,
    required this.repository,
    required this.profileId,
    required this.gradeLevel,
    this.initialChapterId,
    this.levelService,
  });

  final PracticeRepository repository;
  final String profileId;
  final GradeLevel gradeLevel;
  final int? initialChapterId;
  final LocalLevelService? levelService;

  @override
  ConsumerState<LevelModePage> createState() => _LevelModePageState();
}

class _LevelModePageState extends ConsumerState<LevelModePage> {
  late final LocalLevelService _levelService;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _currentLevelNodeKey = GlobalKey(debugLabel: 'current-level-node');
  Future<_LevelModeData>? _pageFuture;
  String? _lastAutoScrollTargetId;

  @override
  void initState() {
    super.initState();
    _levelService = widget.levelService ??
        LocalLevelService(
          db: ref.read(localDatabaseProvider),
          profileId: widget.profileId,
          mathEngine: ref.read(mathEngineProvider),
        );
    _loadPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPage({int? chapterId}) async {
    final targetChapterId = chapterId ?? widget.initialChapterId;
    setState(() {
      _pageFuture = _loadPageData(targetChapterId);
    });
  }

  Future<_LevelModeData> _loadPageData(int? requestedChapterId) async {
    final chapters = await _levelService.getChapters();
    final chapterDetails = <ChapterWithLevels>[];

    for (final chapter in chapters.where((item) => item.isUnlocked)) {
      chapterDetails.add(await _levelService.getChapter(chapter.chapterId));
    }

    await _hydrateProgressStore();

    final latestUnlockedChapterId = _resolveLatestUnlockedChapterId(chapters);
    final activeChapterId = _resolveActiveChapterId(
      chapterDetails,
      requestedChapterId,
      latestUnlockedChapterId,
    );

    final activeChapter = chapterDetails.firstWhere(
      (chapter) => chapter.chapterId == activeChapterId,
      orElse: () => chapterDetails.first,
    );
    final allChaptersCompleted = chapters.isNotEmpty &&
        chapters.every((chapter) => chapter.isUnlocked) &&
        chapterDetails.length == chapters.length &&
        chapterDetails.every(
          (chapter) => chapter.completedLevels >= chapter.levels.length,
        );

    return _LevelModeData(
      chapters: chapters,
      chapterDetails: chapterDetails,
      latestUnlockedChapterId: latestUnlockedChapterId,
      activeChapter: activeChapter,
      allChaptersCompleted: allChaptersCompleted,
    );
  }

  int _resolveLatestUnlockedChapterId(List<ChapterProgress> chapters) {
    final unlockedChapterIds = chapters
        .where((chapter) => chapter.isUnlocked)
        .map((chapter) => chapter.chapterId)
        .toList()
      ..sort();

    if (unlockedChapterIds.isNotEmpty) {
      return unlockedChapterIds.last;
    }
    return chapters.isNotEmpty ? chapters.first.chapterId : 1;
  }

  int _resolveActiveChapterId(
    List<ChapterWithLevels> chapterDetails,
    int? requestedChapterId,
    int latestUnlockedChapterId,
  ) {
    if (requestedChapterId != null) {
      final requestedChapter = chapterDetails.cast<ChapterWithLevels?>().firstWhere(
            (chapter) => chapter?.chapterId == requestedChapterId,
            orElse: () => null,
          );
      if (requestedChapter != null &&
          requestedChapter.completedLevels < requestedChapter.levels.length) {
        return requestedChapterId;
      }
    }

    for (final chapter in chapterDetails) {
      if (chapter.completedLevels < chapter.levels.length) {
        return chapter.chapterId;
      }
    }

    return latestUnlockedChapterId;
  }

  Future<void> _hydrateProgressStore() async {
    try {
      final allProgress = await _levelService.getAllProgress();
      final progressStore = ref.read(levelProgressStoreProvider);

      if (allProgress['levels'] != null) {
        final levelsData = allProgress['levels'] as List<dynamic>;
        for (final levelData in levelsData) {
          final progress = LevelProgress.fromJson(levelData);
          final levelId = progress.levelId;
          final chapterMatch = RegExp(r'ch(\d+)-l\d+').firstMatch(levelId);
          if (chapterMatch != null) {
            final chapterId = 'ch${chapterMatch.group(1)}';
            progressStore.updateProgress(chapterId, levelId, progress);
          }
        }
      }
    } catch (e) {
      debugPrint('加载进度失败：$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: tokens.backgroundBase,
      body: FutureBuilder<_LevelModeData>(
        future: _pageFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 64, color: colors.outline),
                  const SizedBox(height: 16),
                  Text('加载失败', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.outline,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(onPressed: _loadPage, child: const Text('重试')),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('章节不存在'));
          }

          final data = snapshot.data!;
          final progressMap = _progressMapForChapter(data.activeChapter);
          if (!data.allChaptersCompleted) {
            _scheduleAutoScrollToLatestLevel(data.activeChapter, progressMap);
          }
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [tokens.backgroundBase, tokens.backgroundDeep],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ChapterHero(
                          chapter: data.activeChapter,
                          isLatestUnlocked: data.activeChapter.chapterId ==
                              data.latestUnlockedChapterId,
                        ),
                        const SizedBox(height: 28),
                        if (data.allChaptersCompleted)
                          const _AllClearCard()
                        else
                          _ChallengeTrack(
                            chapter: data.activeChapter,
                            progressMap: progressMap,
                            currentTargetLevelId: _latestLevelTargetId(
                                data.activeChapter, progressMap),
                            currentTargetKey: _currentLevelNodeKey,
                            onLevelTap: (level) =>
                                _startLevel(data.activeChapter, level),
                          ),
                        const SizedBox(height: 24),
                        if (!data.allChaptersCompleted)
                          Text(
                            '通过关卡获得星星，收集 ${data.activeChapter.requiredStars} 颗星解锁下一章',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: tokens.textMuted,
                                ),
                            textAlign: TextAlign.center,
                          ),
                      ],
                    ),
                  ),
                  const Positioned(
                    top: 0,
                    left: 0,
                    child: PracticeModeBackButton(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Map<String, LevelProgress> _progressMapForChapter(ChapterWithLevels chapter) {
    final progressStore = ref.watch(levelProgressStoreProvider);
    final progressMap = <String, LevelProgress>{};
    for (final level in chapter.levels) {
      final progress = progressStore.getProgress(
        'ch${chapter.chapterId}',
        level.id,
      );
      if (progress != null) {
        progressMap[level.id] = progress;
      }
    }
    return progressMap;
  }

  void _scheduleAutoScrollToLatestLevel(
    ChapterWithLevels chapter,
    Map<String, LevelProgress> progressMap,
  ) {
    final targetLevelId = _latestLevelTargetId(chapter, progressMap);
    if (targetLevelId == null || targetLevelId == _lastAutoScrollTargetId) {
      return;
    }

    _lastAutoScrollTargetId = targetLevelId;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (!_scrollController.hasClients) return;
      final targetContext = _currentLevelNodeKey.currentContext;
      if (targetContext == null || !targetContext.mounted) return;
      final renderObject = targetContext.findRenderObject();
      if (renderObject == null || !renderObject.attached) return;

      await Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: 0.35,
      );
    });
  }

  String? _latestLevelTargetId(
    ChapterWithLevels chapter,
    Map<String, LevelProgress> progressMap,
  ) {
    final levels = chapter.levels;
    if (levels.isEmpty) {
      return null;
    }

    final completedLevels = levels.where((level) {
      final progress = progressMap[level.id];
      return progress != null && progress.stars > 0;
    }).length;
    if (completedLevels >= levels.length) {
      return null;
    }

    for (var index = 0; index < levels.length; index++) {
      final progress = progressMap[levels[index].id];
      final isCompleted = progress != null && progress.stars > 0;
      if (!isCompleted && _isLevelUnlocked(levels, progressMap, index)) {
        return levels[index].id;
      }
    }

    return null;
  }

  bool _isLevelUnlocked(
    List<LevelConfig> levels,
    Map<String, LevelProgress> progressMap,
    int index,
  ) {
    if (index == 0) return true;
    final previousProgress = progressMap[levels[index - 1].id];
    return previousProgress != null && previousProgress.stars > 0;
  }

  void _startLevel(ChapterWithLevels chapter, LevelConfig level) async {
    final progressStore = ref.read(levelProgressStoreProvider);
    final levelIndex =
        chapter.levels.indexWhere((candidate) => candidate.id == level.id);

    if (levelIndex > 0) {
      final prevLevel = chapter.levels[levelIndex - 1];
      final prevProgress =
          progressStore.getProgress('ch${chapter.chapterId}', prevLevel.id);
      if (prevProgress == null || prevProgress.stars <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('请先完成前一关')),
        );
        return;
      }
    }

    try {
      final startResponse = await _levelService.startLevel(
        levelId: level.id,
        gradeLevel: widget.gradeLevel.name,
      );

      final adaptedQuestions = startResponse.questions
          .map((question) => LevelQuestionAdapter(question))
          .toList();

      if (!mounted) return;
      Navigator.of(context)
          .push(
        MaterialPageRoute<void>(
          builder: (_) => QuestionRunnerPage(
            controller: QuestionRunnerController(
              questions: adaptedQuestions,
              levelConfig: level,
              sessionId: startResponse.sessionId,
              levelId: level.id,
            ),
            title: level.name,
            mode: PracticeMode.level,
            repository: widget.repository,
            profileId: widget.profileId,
            gradeLevel: widget.gradeLevel,
            levelConfig: level,
            levelService: _levelService,
            progressStore: ref.read(levelProgressStoreProvider),
          ),
        ),
      )
          .then((_) {
        _loadPage(chapterId: chapter.chapterId);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('开始关卡失败：$e')),
      );
    }
  }
}

class _ChapterHero extends StatelessWidget {
  const _ChapterHero({
    required this.chapter,
    required this.isLatestUnlocked,
  });

  final ChapterWithLevels chapter;
  final bool isLatestUnlocked;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final textTheme = Theme.of(context).textTheme;
    final totalLevels = chapter.levels.length;
    final progressValue =
        totalLevels == 0 ? 0.0 : chapter.completedLevels / totalLevels;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chapter.chapterId.toString().padLeft(2, '0'),
                style: textTheme.displayLarge?.copyWith(
                  color: tokens.accentLime.withValues(alpha: 0.45),
                  fontWeight: FontWeight.w900,
                  height: 0.92,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                chapter.name,
                style: textTheme.headlineMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _HeroTag(label: '一共 $totalLevels 关卡'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 128,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '当前章节进度',
                style: textTheme.labelSmall?.copyWith(
                  color: tokens.textMuted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progressValue,
                  minHeight: 8,
                  backgroundColor: tokens.panelSurfaceHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(tokens.accentLime),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                '${chapter.completedLevels} / $totalLevels 已完成',
                style: textTheme.titleSmall?.copyWith(
                  color: tokens.accentLime,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroTag extends StatelessWidget {
  const _HeroTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tokens.panelSurfaceHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: tokens.softBorder.withValues(alpha: 0.35)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: tokens.textSecondary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
      ),
    );
  }
}

class _ChallengeTrack extends StatelessWidget {
  const _ChallengeTrack({
    required this.chapter,
    required this.progressMap,
    required this.currentTargetLevelId,
    required this.currentTargetKey,
    required this.onLevelTap,
  });

  final ChapterWithLevels chapter;
  final Map<String, LevelProgress> progressMap;
  final String? currentTargetLevelId;
  final Key currentTargetKey;
  final ValueChanged<LevelConfig> onLevelTap;

  @override
  Widget build(BuildContext context) {
    final regularLevels = chapter.levels.length > 1
        ? chapter.levels.sublist(0, chapter.levels.length - 1)
        : chapter.levels;
    final bossLevel = chapter.levels.length > 1 ? chapter.levels.last : null;
    final currentLevelId = _currentLevelId(regularLevels);
    final currentLevelNumber =
        regularLevels.indexWhere((level) => level.id == currentLevelId) + 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final trackWidth = math.min(constraints.maxWidth, 420.0);
        return Center(
          child: SizedBox(
            width: trackWidth,
            child: Column(
              children: [
                if (regularLevels.isNotEmpty)
                  _TrackCanvas(
                    levels: regularLevels,
                    currentLevelId: currentLevelId,
                    progressMap: progressMap,
                    currentTargetLevelId: currentTargetLevelId,
                    currentTargetKey: currentTargetKey,
                    onLevelTap: onLevelTap,
                    trackWidth: trackWidth,
                  ),
                if (bossLevel != null) ...[
                  const SizedBox(height: 28),
                  _BossLevelCard(
                    key: bossLevel.id == currentTargetLevelId
                        ? currentTargetKey
                        : null,
                    chapter: chapter,
                    level: bossLevel,
                    isUnlocked: _isLevelUnlocked(
                        chapter.levels, chapter.levels.length - 1),
                    onTap: () => onLevelTap(bossLevel),
                  ),
                ],
                if (currentLevelId != null) ...[
                  const SizedBox(height: 20),
                  Text(
                    currentLevelNumber > 0 ? '沿着路径继续推进当前章节' : '继续推进你的主线闯关',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: calcMasterTokens(context).textMuted,
                        ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String? _currentLevelId(List<LevelConfig> levels) {
    for (var i = 0; i < levels.length; i++) {
      final progress = progressMap[levels[i].id];
      if (progress == null || progress.stars == 0) {
        if (_isLevelUnlocked(levels, i)) {
          return levels[i].id;
        }
      }
    }
    return null;
  }

  bool _isLevelUnlocked(List<LevelConfig> levels, int index) {
    if (index == 0) return true;
    final previousProgress = progressMap[levels[index - 1].id];
    return previousProgress != null && previousProgress.stars > 0;
  }
}

class _TrackCanvas extends StatelessWidget {
  const _TrackCanvas({
    required this.levels,
    required this.currentLevelId,
    required this.progressMap,
    required this.currentTargetLevelId,
    required this.currentTargetKey,
    required this.onLevelTap,
    required this.trackWidth,
  });

  final List<LevelConfig> levels;
  final String? currentLevelId;
  final Map<String, LevelProgress> progressMap;
  final String? currentTargetLevelId;
  final Key currentTargetKey;
  final ValueChanged<LevelConfig> onLevelTap;
  final double trackWidth;

  @override
  Widget build(BuildContext context) {
    const nodeSize = 80.0;
    const spacing = 34.0;
    final amplitude = math.min(trackWidth * 0.28, 88.0);
    final offsets = <double>[
      0,
      amplitude * 0.95,
      amplitude * 0.42,
      -amplitude * 0.58,
      -amplitude,
      -amplitude * 0.18,
      amplitude * 0.72,
      amplitude * 0.18,
      -amplitude * 0.68,
      -amplitude * 0.08,
    ];
    final totalHeight = levels.length * (nodeSize + spacing);

    return SizedBox(
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _TrackPathPainter(
                centerX: trackWidth / 2,
                topPadding: nodeSize / 2,
                rowHeight: nodeSize + spacing,
                offsets: List.generate(
                  levels.length,
                  (index) => offsets[index % offsets.length],
                ),
              ),
            ),
          ),
          for (var index = 0; index < levels.length; index++)
            Builder(
              builder: (context) {
                final level = levels[index];
                final progress = progressMap[level.id];
                final stars = progress?.stars ?? 0;
                final isCompleted = stars > 0;
                final isCurrent = level.id == currentLevelId;
                final isLocked =
                    !isCompleted && !isCurrent && !_isUnlocked(index);
                final dx = offsets[index % offsets.length];
                final top = index * (nodeSize + spacing);
                final rawLeft = (trackWidth / 2) + dx - (nodeSize / 2);
                final left = rawLeft.clamp(0.0, trackWidth - nodeSize);

                return Positioned(
                  top: top,
                  left: left,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      _LevelNode(
                        key: level.id == currentTargetLevelId
                            ? currentTargetKey
                            : null,
                        levelNumber: index + 1,
                        stars: stars,
                        isCompleted: isCompleted,
                        isCurrent: isCurrent,
                        isLocked: isLocked,
                        onTap: isLocked ? null : () => onLevelTap(level),
                      ),
                      if (isCurrent)
                        Positioned(
                          top: -34,
                          left: -18,
                          child: _CurrentCallout(),
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  bool _isUnlocked(int index) {
    if (index == 0) return true;
    final previousProgress = progressMap[levels[index - 1].id];
    return previousProgress != null && previousProgress.stars > 0;
  }
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({
    super.key,
    required this.levelNumber,
    required this.stars,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLocked,
    required this.onTap,
  });

  final int levelNumber;
  final int stars;
  final bool isCompleted;
  final bool isCurrent;
  final bool isLocked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final textTheme = Theme.of(context).textTheme;
    final backgroundColor = isCurrent
        ? tokens.accentLime
        : isLocked
            ? tokens.panelSurface
            : tokens.panelSurfaceHighest;
    final borderColor =
        isCurrent ? Colors.white : tokens.softBorder.withValues(alpha: 0.6);
    final textColor = isCurrent ? tokens.backgroundBase : tokens.textPrimary;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: isCurrent
            ? [
                BoxShadow(
                  color: tokens.accentLime.withValues(alpha: 0.28),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ]
            : [tokens.cardShadow],
      ),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border:
                  Border.all(color: borderColor, width: isCurrent ? 2.2 : 1.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLocked)
                  Icon(Icons.lock_outline_rounded,
                      color: tokens.textFaint, size: 22)
                else
                  Text(
                    levelNumber.toString().padLeft(2, '0'),
                    style: textTheme.headlineSmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                const SizedBox(height: 4),
                if (isCurrent)
                  Text(
                    '进行中',
                    style: textTheme.labelSmall?.copyWith(
                      color: tokens.backgroundBase,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1,
                    ),
                  )
                else if (!isLocked)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) {
                      return Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: index < stars
                            ? tokens.accentLime
                            : tokens.textFaint.withValues(alpha: 0.35),
                      );
                    }),
                  )
                else
                  Text(
                    levelNumber.toString().padLeft(2, '0'),
                    style: textTheme.labelSmall?.copyWith(
                      color: tokens.textFaint,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CurrentCallout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final prompt = levelModeChallengePromptPool[
        math.Random().nextInt(levelModeChallengePromptPool.length)];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.panelSurfaceHighest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: tokens.accentLime.withValues(alpha: 0.24)),
      ),
      child: Text(
        prompt,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: tokens.accentLime,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _BossLevelCard extends StatelessWidget {
  const _BossLevelCard({
    super.key,
    required this.chapter,
    required this.level,
    required this.isUnlocked,
    required this.onTap,
  });

  final ChapterWithLevels chapter;
  final LevelConfig level;
  final bool isUnlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final totalPreview = math.min(3, math.max(1, chapter.levels.length - 1));

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.panelSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.accentPurple.withValues(alpha: 0.35)),
        boxShadow: [tokens.cardShadow],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '最终挑战',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Color.lerp(tokens.accentPurple, Colors.white, 0.35),
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              level.name,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              isUnlocked ? '已解锁，准备开启这一章的压轴挑战。' : '解锁前置关卡以开启此史诗挑战',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: tokens.textMuted,
                  ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (var i = 0; i < totalPreview; i++) ...[
                  Transform.translate(
                    offset: Offset(i == 0 ? 0 : -6.0 * i, 0),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: tokens.panelSurfaceHighest,
                        shape: BoxShape.circle,
                        border: Border.all(color: tokens.panelSurface),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${i + 1}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: tokens.textPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                Icon(
                  isUnlocked
                      ? Icons.workspace_premium_rounded
                      : Icons.lock_open_rounded,
                  color: isUnlocked
                      ? tokens.accentLime
                      : tokens.textFaint.withValues(alpha: 0.3),
                ),
              ],
            ),
            if (isUnlocked) ...[
              const SizedBox(height: 18),
              FilledButton(
                onPressed: onTap,
                child: const Text('开始最终挑战'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AllClearCard extends StatelessWidget {
  const _AllClearCard();

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.panelSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.accentLime.withValues(alpha: 0.35)),
        boxShadow: [tokens.cardShadow],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '已完成全部章节',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const SizedBox(height: 10),
            Text(
              '这一年级的闯关主线已经全部通关，后续可以继续刷星、练习提速，或者切换其他学习内容。',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: tokens.textMuted,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackPathPainter extends CustomPainter {
  const _TrackPathPainter({
    required this.centerX,
    required this.topPadding,
    required this.rowHeight,
    required this.offsets,
  });

  final double centerX;
  final double topPadding;
  final double rowHeight;
  final List<double> offsets;

  @override
  void paint(Canvas canvas, Size size) {
    if (offsets.length < 2) return;

    final paint = Paint()
      ..color = const Color(0xFF6A5FC1).withValues(alpha: 0.45)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final dashPath = Path();

    final path = Path();
    final start = Offset(centerX + offsets.first, topPadding);
    path.moveTo(start.dx, start.dy);

    for (var index = 1; index < offsets.length; index++) {
      final previousY = topPadding + (index - 1) * rowHeight;
      final currentY = topPadding + index * rowHeight;
      final previousX = centerX + offsets[index - 1];
      final currentX = centerX + offsets[index];
      final controlY = (previousY + currentY) / 2;

      path.cubicTo(
        previousX,
        controlY,
        currentX,
        controlY,
        currentX,
        currentY,
      );
    }

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      var iterations = 0;
      const dashLength = 10.0;
      const dashGap = 10.0;
      while (distance < metric.length) {
        iterations += 1;
        guardLoopIteration(
          iteration: iterations,
          label: '_TrackPathPainter.paint',
        );
        final next = math.min(distance + dashLength, metric.length);
        dashPath.addPath(metric.extractPath(distance, next), Offset.zero);
        distance += dashLength + dashGap;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant _TrackPathPainter oldDelegate) {
    return oldDelegate.centerX != centerX ||
        oldDelegate.topPadding != topPadding ||
        oldDelegate.rowHeight != rowHeight ||
        oldDelegate.offsets != offsets;
  }
}

class _LevelModeData {
  const _LevelModeData({
    required this.chapters,
    required this.chapterDetails,
    required this.latestUnlockedChapterId,
    required this.activeChapter,
    required this.allChaptersCompleted,
  });

  final List<ChapterProgress> chapters;
  final List<ChapterWithLevels> chapterDetails;
  final int latestUnlockedChapterId;
  final ChapterWithLevels activeChapter;
  final bool allChaptersCompleted;
}
