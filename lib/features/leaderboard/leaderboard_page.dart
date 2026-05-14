import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/leaderboard_snapshot.dart';
import 'package:calc_master/core/services/local_leaderboard_service.dart';
import 'package:calc_master/features/profile/profile_avatar_art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef LeaderboardSnapshotLoader = Future<LeaderboardSnapshot> Function();

class LeaderboardPage extends ConsumerStatefulWidget {
  const LeaderboardPage({
    super.key,
    this.snapshotLoader,
  });

  final LeaderboardSnapshotLoader? snapshotLoader;

  @override
  ConsumerState<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends ConsumerState<LeaderboardPage> {
  Future<LeaderboardSnapshot>? _future;

  @override
  void initState() {
    super.initState();
    _future = widget.snapshotLoader?.call() ??
        LocalLeaderboardService(
          db: ref.read(localDatabaseProvider),
          activeProfileStore: ref.read(activeProfileStoreProvider),
        ).getExperienceLeaderboard();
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
          child: FutureBuilder<LeaderboardSnapshot>(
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
                      '排行榜加载失败：${snapshot.error}',
                      style: TextStyle(color: tokens.textPrimary),
                    ),
                  ),
                );
              }

              final data = snapshot.data!;
              final podiumEntries = data.topEntries.take(3).toList(growable: false);
              final listEntries = data.topEntries.skip(3).toList(growable: false);

              return Column(
                children: [
                  _LeaderboardTopBar(
                    onBack: () => Navigator.of(context).maybePop(),
                    entryCount: data.topEntries.length,
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                      children: [
                        if (podiumEntries.isNotEmpty) ...[
                          _PodiumSection(entries: podiumEntries),
                          const SizedBox(height: 24),
                        ],
                        _LeaderboardList(entries: listEntries),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: FutureBuilder<LeaderboardSnapshot>(
          future: _future,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox.shrink();
            }
            return _CurrentProfileBar(entry: snapshot.data!.currentProfile);
          },
        ),
      ),
    );
  }
}

class _LeaderboardTopBar extends StatelessWidget {
  const _LeaderboardTopBar({
    required this.onBack,
    required this.entryCount,
  });

  final VoidCallback onBack;
  final int entryCount;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: const Color(0xCC1E182D),
        border: Border(
          bottom: BorderSide(color: tokens.softBorder.withValues(alpha: 0.16)),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: tokens.textPrimary,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '全服排行榜',
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '按档案总经验值排名',
                  style: TextStyle(
                    color: tokens.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: tokens.panelSurface,
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: tokens.accentLime.withValues(alpha: 0.24)),
            ),
            child: Text(
              'TOP $entryCount',
              style: TextStyle(
                color: tokens.accentLime,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardList extends StatelessWidget {
  const _LeaderboardList({
    required this.entries,
  });

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: entries
          .map((entry) => _LeaderboardRow(entry: entry))
          .toList(growable: false),
    );
  }
}

class _PodiumSection extends StatelessWidget {
  const _PodiumSection({
    required this.entries,
  });

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    final second = entries.length > 1 ? entries[1] : null;
    final first = entries.isNotEmpty ? entries[0] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _PodiumCard(
            entry: second,
            emphasis: _PodiumEmphasis.secondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PodiumCard(
            entry: first,
            emphasis: _PodiumEmphasis.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PodiumCard(
            entry: third,
            emphasis: _PodiumEmphasis.tertiary,
          ),
        ),
      ],
    );
  }
}

enum _PodiumEmphasis { primary, secondary, tertiary }

class _PodiumCard extends StatelessWidget {
  const _PodiumCard({
    required this.entry,
    required this.emphasis,
  });

  final LeaderboardEntry? entry;
  final _PodiumEmphasis emphasis;

  @override
  Widget build(BuildContext context) {
    if (entry == null) {
      return const SizedBox.shrink();
    }

    final tokens = calcMasterTokens(context);
    final isPrimary = emphasis == _PodiumEmphasis.primary;
    final accent = switch (emphasis) {
      _PodiumEmphasis.primary => tokens.accentLime,
      _PodiumEmphasis.secondary => const Color(0xFFC7BFFF),
      _PodiumEmphasis.tertiary => const Color(0xFFFFB287),
    };

    return Container(
      padding: EdgeInsets.fromLTRB(12, isPrimary ? 8 : 18, 12, 14),
      decoration: BoxDecoration(
        color: tokens.panelSurfaceHighest
            .withValues(alpha: isPrimary ? 0.94 : 0.84),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: accent.withValues(alpha: 0.7),
          width: isPrimary ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: isPrimary ? 0.2 : 0.1),
            blurRadius: isPrimary ? 28 : 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isPrimary)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Icon(Icons.emoji_events_rounded, color: accent, size: 28),
            ),
          ProfileAvatarArt(
            avatarIndex: entry!.avatarIndex,
            size: isPrimary ? 84 : 68,
            isSelected: true,
            showBadge: false,
          ),
          const SizedBox(height: 10),
          Text(
            entry!.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accent,
              fontSize: isPrimary ? 15 : 13,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${_formatNumber(entry!.totalExperience)} EXP',
            style: TextStyle(
              color: tokens.textPrimary,
              fontSize: isPrimary ? 15 : 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '#${entry!.rank}',
            style: TextStyle(
              color: tokens.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  const _LeaderboardRow({
    required this.entry,
  });

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.panelSurface.withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.softBorder.withValues(alpha: 0.14)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Text(
              entry.rank.toString().padLeft(2, '0'),
              style: TextStyle(
                color: tokens.accentPurple.withValues(alpha: 0.7),
                fontSize: 22,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(width: 10),
          ProfileAvatarArt(
            avatarIndex: entry.avatarIndex,
            size: 42,
            isSelected: false,
            showBadge: false,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.displayName,
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'LV.${entry.level}  EXP: ${_formatNumber(entry.totalExperience)}',
                  style: TextStyle(
                    color: tokens.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${_formatNumber(entry.totalExperience)} EXP',
            style: TextStyle(
              color: tokens.accentLime,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentProfileBar extends StatelessWidget {
  const _CurrentProfileBar({
    required this.entry,
  });

  final LeaderboardEntry entry;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(0, 0, 0, 0),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
        decoration: BoxDecoration(
          color: const Color(0xEE171126),
          border: Border(
            top: BorderSide(color: tokens.accentLime.withValues(alpha: 0.14)),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 24,
              offset: Offset(0, -10),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: tokens.accentLime,
                            width: 2,
                          ),
                        ),
                        child: ProfileAvatarArt(
                          avatarIndex: entry.avatarIndex,
                          size: 48,
                          isSelected: true,
                          showBadge: false,
                        ),
                      ),
                      Positioned(
                        left: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.accentLime,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: tokens.backgroundBase,
                              width: 2,
                            ),
                          ),
                          child: const Text(
                            '我',
                            style: TextStyle(
                              color: Color(0xFF171126),
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${entry.displayName}（您）',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: tokens.accentLime,
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '当前排名: #${entry.rank}',
                          style: TextStyle(
                            color: const Color(0xFFC7BFFF),
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatNumber(entry.totalExperience),
                  style: TextStyle(
                    color: tokens.accentLime,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'TOTAL EXP',
                  style: TextStyle(
                    color: Color(0xFFC7BFFF),
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _formatNumber(int value) {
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
