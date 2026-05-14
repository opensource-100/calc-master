import 'dart:math' as math;

import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/child_profile.dart';
import 'package:calc_master/core/models/grade_level.dart';
import 'package:calc_master/core/models/leaderboard_snapshot.dart';
import 'package:calc_master/core/models/practice_mode.dart';
import 'package:calc_master/core/models/practice_result.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/core/services/local_leaderboard_service.dart';
import 'package:calc_master/core/services/local_level_service.dart';
import 'package:calc_master/features/leaderboard/leaderboard_page.dart';
import 'package:calc_master/features/practice/endless_mode_page.dart';
import 'package:calc_master/features/practice/free_practice_page.dart';
import 'package:calc_master/features/practice/level_mode_page.dart';
import 'package:calc_master/features/results/history_page.dart';
import 'package:calc_master/features/results/free_practice_result_formatter.dart';
import 'package:calc_master/features/results/result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PracticeHubPage extends ConsumerStatefulWidget {
  const PracticeHubPage({super.key});

  @override
  ConsumerState<PracticeHubPage> createState() => _PracticeHubPageState();
}

class _PracticeHubPageState extends ConsumerState<PracticeHubPage> {
  final Map<String, Future<List<PracticeResult>>> _historyFutures = {};
  final Map<String, Future<_LevelCardProgressData>> _levelCardFutures = {};
  final Map<String, Future<LeaderboardSnapshot>> _leaderboardFutures = {};
  String? _currentProfileId;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(profileSessionProvider.notifier).initialize();
    });
  }

  Future<List<PracticeResult>> _historyFutureFor(String profileId) {
    return _historyFutures.putIfAbsent(
      profileId,
      () => ref.read(practiceRepositoryProvider).loadHistory(profileId),
    );
  }

  Future<void> _refreshHistory(String profileId) async {
    if (!mounted) {
      return;
    }
    setState(() {
      _historyFutures[profileId] =
          ref.read(practiceRepositoryProvider).loadHistory(profileId);
    });
  }

  Future<_LevelCardProgressData> _levelCardFutureFor(ChildProfile profile) {
    return _levelCardFutures.putIfAbsent(
      profile.profileId,
      () => _loadLevelCardProgress(profile.profileId, profile.gradeLevel),
    );
  }

  Future<void> _refreshLevelCard(ChildProfile profile) async {
    if (!mounted) {
      return;
    }
    setState(() {
      _levelCardFutures[profile.profileId] =
          _loadLevelCardProgress(profile.profileId, profile.gradeLevel);
    });
  }

  Future<LeaderboardSnapshot> _leaderboardFutureFor(String profileId) {
    return _leaderboardFutures.putIfAbsent(
      profileId,
      () => LocalLeaderboardService(
        db: ref.read(localDatabaseProvider),
        activeProfileStore: ref.read(activeProfileStoreProvider),
      ).getExperienceLeaderboard(),
    );
  }

  Future<void> _openLeaderboard() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LeaderboardPage(),
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _leaderboardFutures.clear();
    });
  }

  Future<_LevelCardProgressData> _loadLevelCardProgress(
    String profileId,
    GradeLevel gradeLevel,
  ) async {
    final levelService = LocalLevelService(
      db: ref.read(localDatabaseProvider),
      profileId: profileId,
      mathEngine: ref.read(mathEngineProvider),
    );
    final chapters = await levelService.getChapters();
    if (chapters.isEmpty) {
      return const _LevelCardProgressData(progressValue: 0, progressTarget: 0);
    }

    final unlocked = chapters.where((chapter) => chapter.isUnlocked).toList()
      ..sort((a, b) => a.chapterId.compareTo(b.chapterId));
    final activeChapterProgress = unlocked.firstWhere(
      (chapter) => chapter.completedLevels < 10,
      orElse: () => unlocked.isNotEmpty ? unlocked.last : chapters.first,
    );

    final activeChapter =
        await levelService.getChapter(activeChapterProgress.chapterId);
    final totalStarsTarget = activeChapter.levels.length * 3;

    return _LevelCardProgressData(
      progressValue: activeChapter.totalStars,
      progressTarget: totalStarsTarget,
    );
  }

  Future<void> _openFreePractice(ChildProfile profile) async {
    final repository = ref.read(practiceRepositoryProvider);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FreePracticePage(
          repository: repository,
          profileId: profile.profileId,
          gradeLevel: profile.gradeLevel,
        ),
      ),
    );
    await _refreshHistory(profile.profileId);
    await _refreshLevelCard(profile);
  }

  Future<void> _openLevelMode(ChildProfile profile) async {
    final repository = ref.read(practiceRepositoryProvider);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LevelModePage(
          repository: repository,
          profileId: profile.profileId,
          gradeLevel: profile.gradeLevel,
        ),
      ),
    );
    await _refreshHistory(profile.profileId);
    await _refreshLevelCard(profile);
  }

  Future<void> _openEndlessMode(ChildProfile profile) async {
    final engine = ref.read(mathEngineProvider);
    final repository = ref.read(practiceRepositoryProvider);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EndlessModePage(
          engine: engine,
          repository: repository,
          profileId: profile.profileId,
          gradeLevel: profile.gradeLevel,
        ),
      ),
    );
    await _refreshHistory(profile.profileId);
    await _refreshLevelCard(profile);
  }

  Future<void> _openHistory(ChildProfile profile) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HistoryPage(
          repository: ref.read(practiceRepositoryProvider),
          profileId: profile.profileId,
        ),
      ),
    );
    await _refreshHistory(profile.profileId);
    await _refreshLevelCard(profile);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(profileSessionProvider);
    final practiceRepository = ref.read(practiceRepositoryProvider);
    if ((!session.isInitialized || session.isLoading) &&
        session.activeProfile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final profile = session.activeProfile;
    if (profile == null) {
      return const Center(child: Text('请先创建儿童档案'));
    }

    if (_currentProfileId != profile.profileId) {
      _currentProfileId = profile.profileId;
      _historyFutures.remove(profile.profileId);
      _levelCardFutures.remove(profile.profileId);
      Future<void>.microtask(() async {
        await _refreshHistory(profile.profileId);
        await _refreshLevelCard(profile);
      });
    }

    return FutureBuilder<_PracticeHubData>(
      future: Future.wait<dynamic>([
        _historyFutureFor(profile.profileId),
        _levelCardFutureFor(profile),
      ]).then(
        (values) => _PracticeHubData(
          history: values[0] as List<PracticeResult>,
          levelCard: values[1] as _LevelCardProgressData,
        ),
      ),
      builder: (context, snapshot) {
        final history = snapshot.data?.history ?? const <PracticeResult>[];
        final levelCard = snapshot.data?.levelCard ??
            const _LevelCardProgressData(progressValue: 0, progressTarget: 0);
        final summary = _PracticeHubSummary.fromData(history, levelCard);
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return _PracticeHubScaffold(
          profile: profile,
          repository: practiceRepository,
          summary: summary,
          history: history,
          isLoading: isLoading,
          leaderboardFuture: _leaderboardFutureFor(profile.profileId),
          onOpenLeaderboard: _openLeaderboard,
          onOpenHistory: () => _openHistory(profile),
          onOpenLevelMode: () => _openLevelMode(profile),
          onOpenFreePractice: () => _openFreePractice(profile),
          onOpenEndlessMode: () => _openEndlessMode(profile),
        );
      },
    );
  }
}

class _PracticeHubScaffold extends StatelessWidget {
  const _PracticeHubScaffold({
    required this.profile,
    required this.repository,
    required this.summary,
    required this.history,
    required this.isLoading,
    required this.leaderboardFuture,
    required this.onOpenLeaderboard,
    required this.onOpenHistory,
    required this.onOpenLevelMode,
    required this.onOpenFreePractice,
    required this.onOpenEndlessMode,
  });

  final ChildProfile profile;
  final PracticeRepository repository;
  final _PracticeHubSummary summary;
  final List<PracticeResult> history;
  final bool isLoading;
  final Future<LeaderboardSnapshot> leaderboardFuture;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenLevelMode;
  final VoidCallback onOpenFreePractice;
  final VoidCallback onOpenEndlessMode;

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
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            _PracticeTopAppBar(
              profile: profile,
              leaderboardFuture: leaderboardFuture,
              onOpenLeaderboard: onOpenLeaderboard,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _PracticePageTitle(),
                        const SizedBox(height: 16),
                        _ModeGrid(
                          summary: summary,
                          onOpenLevelMode: onOpenLevelMode,
                          onOpenFreePractice: onOpenFreePractice,
                          onOpenEndlessMode: onOpenEndlessMode,
                        ),
                        const SizedBox(height: 24),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final useColumn = constraints.maxWidth < 900;
                            if (useColumn) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _RecentActivityPanel(
                                    profileId: profile.profileId,
                                    repository: repository,
                                    history: history,
                                    isLoading: isLoading,
                                    onOpenHistory: onOpenHistory,
                                  ),
                                  const SizedBox(height: 24),
                                  _DailyInsightPanel(
                                    summary: summary,
                                    onContinue: summary.recommendedMode ==
                                            PracticeMode.level
                                        ? onOpenLevelMode
                                        : onOpenFreePractice,
                                  ),
                                ],
                              );
                            }

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 7,
                                  child: _RecentActivityPanel(
                                    profileId: profile.profileId,
                                    repository: repository,
                                    history: history,
                                    isLoading: isLoading,
                                    onOpenHistory: onOpenHistory,
                                  ),
                                ),
                                const SizedBox(width: 24),
                                Expanded(
                                  flex: 5,
                                  child: _DailyInsightPanel(
                                    summary: summary,
                                    onContinue: summary.recommendedMode ==
                                            PracticeMode.level
                                        ? onOpenLevelMode
                                        : onOpenFreePractice,
                                  ),
                                ),
                              ],
                            );
                          },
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
    );
  }
}

class _PracticeHubSummary {
  const _PracticeHubSummary({
    required this.totalStars,
    required this.levelProgressValue,
    required this.levelProgressTarget,
    required this.freePracticeTags,
    required this.endlessHighScore,
    required this.recentHeadline,
    required this.recentSubhead,
    required this.recommendedMode,
  });

  factory _PracticeHubSummary.fromData(
    List<PracticeResult> history,
    _LevelCardProgressData levelCard,
  ) {
    final totalStars =
        history.fold<int>(0, (sum, item) => sum + (item.stars ?? 0));
    final endlessHighScore = history
        .where((item) => item.mode == PracticeMode.endless)
        .fold<int>(0, (maxScore, item) => math.max(maxScore, item.score));
    final latestAccuracy = history.isEmpty
        ? 0
        : FreePracticeResultFormatter.accuracyPercent(
            history.first.correctCount,
            history.first.totalCount,
          );

    return _PracticeHubSummary(
      totalStars: totalStars,
      levelProgressValue: levelCard.progressValue,
      levelProgressTarget: levelCard.progressTarget,
      freePracticeTags: const ['加法', '减法', '乘法', '除法'],
      endlessHighScore: endlessHighScore,
      recentHeadline: history.isEmpty
          ? '今天还没有练习记录'
          : FreePracticeResultFormatter.headline(latestAccuracy),
      recentSubhead: history.isEmpty
          ? '从自由练习开始，快速找回节奏。'
          : FreePracticeResultFormatter.subhead(latestAccuracy),
      recommendedMode: history.isEmpty ? PracticeMode.free : history.first.mode,
    );
  }

  final int totalStars;
  final int levelProgressValue;
  final int levelProgressTarget;
  final List<String> freePracticeTags;
  final int endlessHighScore;
  final String recentHeadline;
  final String recentSubhead;
  final PracticeMode recommendedMode;
}

class _PracticeHubData {
  const _PracticeHubData({
    required this.history,
    required this.levelCard,
  });

  final List<PracticeResult> history;
  final _LevelCardProgressData levelCard;
}

class _LevelCardProgressData {
  const _LevelCardProgressData({
    required this.progressValue,
    required this.progressTarget,
  });

  final int progressValue;
  final int progressTarget;
}

class _PracticeTopAppBar extends StatelessWidget {
  const _PracticeTopAppBar({
    required this.profile,
    required this.leaderboardFuture,
    required this.onOpenLeaderboard,
  });

  final ChildProfile profile;
  final Future<LeaderboardSnapshot> leaderboardFuture;
  final VoidCallback onOpenLeaderboard;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
      decoration: BoxDecoration(
        color: const Color(0xCC1E182D),
        border: Border(
          bottom: BorderSide(color: tokens.softBorder.withValues(alpha: 0.12)),
        ),
        boxShadow: [
          BoxShadow(
            color: tokens.accentPurple.withValues(alpha: 0.08),
            blurRadius: 40,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Row(
              children: [
                Text(
                  profile.displayName,
                  style: TextStyle(
                    color: tokens.accentLime,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.7,
                  ),
                ),
                const Spacer(),
                InkWell(
                  onTap: onOpenLeaderboard,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: FutureBuilder<LeaderboardSnapshot>(
                      future: leaderboardFuture,
                      builder: (context, snapshot) {
                        final rankLabel = snapshot.hasData
                            ? '#${_formatRankingValue(snapshot.data!.currentProfile.rank)}'
                            : '查看榜单';
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.leaderboard_rounded,
                                    size: 12, color: Color(0xFFC7BFFF)),
                                const SizedBox(width: 4),
                                Text(
                                  'RANKING',
                                  style: TextStyle(
                                    color: tokens.accentLime,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              rankLabel,
                              style: const TextStyle(
                                color: Color(0xFFC7BFFF),
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                              ),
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
        ),
      ),
    );
  }
}

String _formatRankingValue(int value) {
  final raw = value.toString();
  final buffer = StringBuffer();

  for (var index = 0; index < raw.length; index++) {
    final reverseIndex = raw.length - index;
    buffer.write(raw[index]);
    if (reverseIndex > 1 && reverseIndex % 3 == 1) {
      buffer.write(',');
    }
  }

  return buffer.toString();
}

class _PracticePageTitle extends StatelessWidget {
  const _PracticePageTitle();

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '练习中心',
          style: TextStyle(
            color: tokens.textPrimary,
            fontSize: 36,
            fontWeight: FontWeight.w900,
            height: 1.0,
            letterSpacing: -1.2,
          ),
        ),
      ],
    );
  }
}

class _ModeGrid extends StatelessWidget {
  const _ModeGrid({
    required this.summary,
    required this.onOpenLevelMode,
    required this.onOpenFreePractice,
    required this.onOpenEndlessMode,
  });

  final _PracticeHubSummary summary;
  final VoidCallback onOpenLevelMode;
  final VoidCallback onOpenFreePractice;
  final VoidCallback onOpenEndlessMode;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useColumn = constraints.maxWidth < 860;
        final children = [
          _CompactModeCard.level(
            progressValue: summary.levelProgressValue,
            progressTarget: summary.levelProgressTarget,
            onTap: onOpenLevelMode,
          ),
          _CompactModeCard.free(
            tags: summary.freePracticeTags,
            onTap: onOpenFreePractice,
          ),
          _CompactModeCard.endless(
            highScore: summary.endlessHighScore,
            onTap: onOpenEndlessMode,
          ),
        ];

        if (useColumn) {
          return Column(
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                children[i],
              ],
            ],
          );
        }

        return Row(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(width: 12),
              Expanded(child: children[i]),
            ],
          ],
        );
      },
    );
  }
}

class _CompactModeCard extends StatelessWidget {
  const _CompactModeCard._({
    required this.child,
    required this.onTap,
  });

  factory _CompactModeCard.level({
    required int progressValue,
    required int progressTarget,
    required VoidCallback onTap,
  }) {
    return _CompactModeCard._(
      onTap: onTap,
      child: _LevelModeCardContent(
        progressValue: progressValue,
        progressTarget: progressTarget,
      ),
    );
  }

  factory _CompactModeCard.free({
    required List<String> tags,
    required VoidCallback onTap,
  }) {
    return _CompactModeCard._(
      onTap: onTap,
      child: _FreeModeCardContent(tags: tags),
    );
  }

  factory _CompactModeCard.endless({
    required int highScore,
    required VoidCallback onTap,
  }) {
    return _CompactModeCard._(
      onTap: onTap,
      child: _EndlessModeCardContent(highScore: highScore),
    );
  }

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Material(
      color: tokens.panelSurfaceHigh.withValues(alpha: 0.42),
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border:
                Border.all(color: tokens.softBorder.withValues(alpha: 0.12)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _LevelModeCardContent extends StatelessWidget {
  const _LevelModeCardContent({
    required this.progressValue,
    required this.progressTarget,
  });

  final int progressValue;
  final int progressTarget;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final ratio = progressTarget == 0
        ? 0.0
        : (progressValue / progressTarget).clamp(0.0, 1.0);

    return Row(
      children: [
        _ModeIconTile(
          background: tokens.accentLime,
          foreground: const Color(0xFF273500),
          icon: Icons.military_tech_rounded,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      '闯关模式',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '$progressValue/$progressTarget',
                    style: TextStyle(
                      color: tokens.accentLime,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 4,
                  backgroundColor: tokens.panelSurfaceHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(tokens.accentLime),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FreeModeCardContent extends StatelessWidget {
  const _FreeModeCardContent({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Row(
      children: [
        _ModeIconTile(
          background: const Color(0xFF443798),
          foreground: const Color(0xFFB4ABFF),
          icon: Icons.edit_note_rounded,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '自由练习',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: tags
                    .map(
                      (tag) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: tokens.panelSurfaceHighest,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            color: Color(0xFFC7BFFF),
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EndlessModeCardContent extends StatelessWidget {
  const _EndlessModeCardContent({required this.highScore});

  final int highScore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ModeIconTile(
          background: const Color(0xFF383147),
          foreground: const Color(0xFFFFB68E),
          icon: Icons.all_inclusive_rounded,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '无限模式',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Text(
                    '最高',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${highScore == 0 ? 0 : highScore}',
                    style: const TextStyle(
                      color: Color(0xFFFFB68E),
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModeIconTile extends StatelessWidget {
  const _ModeIconTile({
    required this.background,
    required this.foreground,
    required this.icon,
  });

  final Color background;
  final Color foreground;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(icon, size: 18, color: foreground),
    );
  }
}

class _RecentActivityPanel extends StatelessWidget {
  const _RecentActivityPanel({
    required this.profileId,
    required this.repository,
    required this.history,
    required this.isLoading,
    required this.onOpenHistory,
  });

  final String profileId;
  final PracticeRepository repository;
  final List<PracticeResult> history;
  final bool isLoading;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '最近活动',
              style: TextStyle(
                color: tokens.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.2,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: onOpenHistory,
              child: Text(
                '查看更多',
                style: TextStyle(
                  color: tokens.accentLime,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (isLoading && history.isEmpty)
          const _LoadingActivityList()
        else if (history.isEmpty)
          _EmptyActivityState(tokens: tokens)
        else
          Column(
            children: history.take(3).map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _CompactActivityRow(
                  item: item,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ResultPage(
                          result: item,
                          profileId: profileId,
                          isHistoryView: true,
                          repository: repository,
                        ),
                      ),
                    );
                  },
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _CompactActivityRow extends StatelessWidget {
  const _CompactActivityRow({
    required this.item,
    required this.onTap,
  });

  final PracticeResult item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final accent = item.mode == PracticeMode.level
        ? tokens.accentLime
        : item.mode == PracticeMode.endless
            ? const Color(0xFFFFB68E)
            : const Color(0xFFC7BFFF);
    final icon = item.mode == PracticeMode.level
        ? Icons.check_circle_rounded
        : item.mode == PracticeMode.endless
            ? Icons.history_rounded
            : Icons.psychology_rounded;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: tokens.panelSurfaceHigh.withValues(alpha: 0.34),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: tokens.softBorder.withValues(alpha: 0.10)),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(icon, size: 16, color: accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_compactSubtitle(item)} · ${_compactTime(item.completedAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: tokens.textMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '+${item.gainedExperience ?? item.score} 经验',
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _compactSubtitle(PracticeResult item) {
    final subtitle = item.subtitle?.trim();
    if (subtitle != null && subtitle.isNotEmpty) {
      return subtitle;
    }
    return item.mode.label;
  }

  String _compactTime(DateTime? completedAt) {
    if (completedAt == null) {
      return '刚刚';
    }
    final now = DateTime.now();
    final diff = now.difference(completedAt);
    if (diff.inMinutes < 60) {
      return '${math.max(diff.inMinutes, 1)}分钟前';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}小时前';
    }
    if (diff.inDays == 1) {
      return '昨天';
    }
    return '${completedAt.month}月${completedAt.day}日';
  }
}

class _DailyInsightPanel extends StatelessWidget {
  const _DailyInsightPanel({
    required this.summary,
    required this.onContinue,
  });

  final _PracticeHubSummary summary;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFC2EF4E),
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x26C2EF4E),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -28,
            right: -24,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFF110B1F).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '每日洞察',
                style: TextStyle(
                  color: Color(0x99516B00),
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                summary.recentHeadline,
                style: const TextStyle(
                  color: Color(0xFF273500),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                summary.recentSubhead,
                style: const TextStyle(
                  color: Color(0xCC273500),
                  fontSize: 11,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onContinue,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF110B1F),
                    foregroundColor: const Color(0xFFC2EF4E),
                    minimumSize: const Size.fromHeight(40),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text(
                    '继续练习',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoadingActivityList extends StatelessWidget {
  const _LoadingActivityList();

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return Column(
      children: List.generate(3, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == 2 ? 0 : 8),
          child: Container(
            height: 66,
            decoration: BoxDecoration(
              color: tokens.panelSurfaceHigh.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        );
      }),
    );
  }
}

class _EmptyActivityState extends StatelessWidget {
  const _EmptyActivityState({
    required this.tokens,
  });

  final CalcMasterThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.panelSurfaceHigh.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: tokens.softBorder.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '还没有最近活动',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '先从自由练习开始，完成后这里会自动更新。',
            style: TextStyle(
              color: tokens.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
