import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/practice_mode.dart';
import 'package:calc_master/core/models/practice_result.dart';
import 'package:calc_master/core/repositories/practice_repository.dart';
import 'package:calc_master/features/results/free_practice_result_formatter.dart';
import 'package:calc_master/features/results/result_page.dart';
import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({
    super.key,
    required this.repository,
    required this.profileId,
  });

  final PracticeRepository repository;
  final String profileId;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Scaffold(
      backgroundColor: const Color(0xFF110B1F),
      appBar: AppBar(
        backgroundColor: tokens.readableTintSurface,
        foregroundColor: tokens.accentLime,
        elevation: 0,
        titleSpacing: 0,
        title: Text(
          '练习记录',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: tokens.accentLime,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
        ),
      ),
      body: FutureBuilder<List<PracticeResult>>(
        future: repository.loadHistory(profileId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final history = snapshot.data ?? const <PracticeResult>[];
          if (history.isEmpty) {
            return _EmptyHistoryState(
              onBackToPractice: () => Navigator.of(context).maybePop(),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            children: _buildGroupedSections(context, history),
          );
        },
      ),
    );
  }

  List<Widget> _buildGroupedSections(
    BuildContext context,
    List<PracticeResult> history,
  ) {
    final grouped = <String, List<PracticeResult>>{};
    final orderedKeys = <String>[];

    for (final item in history) {
      final key = _groupLabel(item.completedAt);
      if (!grouped.containsKey(key)) {
        grouped[key] = <PracticeResult>[];
        orderedKeys.add(key);
      }
      grouped[key]!.add(item);
    }

    final widgets = <Widget>[];
    for (var index = 0; index < orderedKeys.length; index++) {
      final key = orderedKeys[index];
      final items = grouped[key]!;
      widgets.add(_HistorySectionHeader(label: key, sectionIndex: index));
      widgets.add(const SizedBox(height: 10));
      widgets.addAll(
        items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _HistoryRecordCard(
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
          ),
        ),
      );
      if (index != orderedKeys.length - 1) {
        widgets.add(const SizedBox(height: 18));
      }
    }

    return widgets;
  }

  static String _groupLabel(DateTime? completedAt) {
    if (completedAt == null) {
      return '更早';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target =
        DateTime(completedAt.year, completedAt.month, completedAt.day);
    final difference = today.difference(target).inDays;

    if (difference == 0) {
      return '今天';
    }
    if (difference == 1) {
      return '昨天';
    }
    return '${completedAt.year}年${completedAt.month}月${completedAt.day}日';
  }
}

class _HistorySectionHeader extends StatelessWidget {
  const _HistorySectionHeader({
    required this.label,
    required this.sectionIndex,
  });

  final String label;
  final int sectionIndex;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final accent = switch (sectionIndex % 3) {
      0 => tokens.accentLime,
      1 => tokens.accentPurple,
      _ => tokens.panelSurfaceHighest,
    };

    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: tokens.accentPurple,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
        ),
      ],
    );
  }
}

class _HistoryRecordCard extends StatelessWidget {
  const _HistoryRecordCard({
    required this.item,
    required this.onTap,
  });

  final PracticeResult item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final totalTimeSec = FreePracticeResultFormatter.totalTimeSeconds(
      item.averageElapsedMs,
      item.totalCount,
    ).toStringAsFixed(1);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.readableTintSurface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: tokens.shadowColor.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _HistoryModeIcon(mode: item.mode),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _displayTitle(item),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFFE9DEFA),
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatTime(item.completedAt)} · ${item.totalCount}题 | $totalTimeSec秒',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: tokens.accentPurple,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '+${item.gainedExperience ?? item.score} 经验',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: tokens.accentLime,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    if (item.stars != null) ...[
                      const SizedBox(height: 2),
                      _StarRow(stars: item.stars!),
                      Text(
                        '${item.stars} 星',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: tokens.textMuted,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _displayTitle(PracticeResult item) {
    final normalizedTitle = item.displayTitle.trim();
    if (normalizedTitle == item.mode.label) {
      return normalizedTitle;
    }
    return '${item.mode.label} · $normalizedTitle';
  }

  static String _formatTime(DateTime? completedAt) {
    if (completedAt == null) {
      return '--:--';
    }

    final hour = completedAt.hour.toString().padLeft(2, '0');
    final minute = completedAt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _HistoryModeIcon extends StatelessWidget {
  const _HistoryModeIcon({
    required this.mode,
  });

  final PracticeMode mode;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final icon = switch (mode) {
      PracticeMode.level => Icons.emoji_events_rounded,
      PracticeMode.free => Icons.edit_rounded,
      PracticeMode.endless => Icons.all_inclusive_rounded,
    };
    final color = switch (mode) {
      PracticeMode.level => tokens.accentLime,
      PracticeMode.free => tokens.accentPurple,
      PracticeMode.endless => tokens.accentLime,
    };

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: tokens.panelSurfaceHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({
    required this.stars,
  });

  final int stars;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        final filled = index < stars;
        return Padding(
          padding: EdgeInsets.only(right: index == 2 ? 0 : 1),
          child: Icon(
            Icons.star_rounded,
            size: 11,
            color: filled ? tokens.accentLime : tokens.panelSurfaceHighest,
          ),
        );
      }),
    );
  }
}

class _EmptyHistoryState extends StatelessWidget {
  const _EmptyHistoryState({
    required this.onBackToPractice,
  });

  final VoidCallback onBackToPractice;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.readableTintSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: tokens.softBorder),
            boxShadow: [tokens.cardShadow],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: tokens.panelSurfaceHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.history_rounded,
                    color: tokens.accentLime,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '还没有练习记录',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '完成练习后，记录会自动保存在这里',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: tokens.textMuted,
                      ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: tokens.accentLime,
                    foregroundColor: const Color(0xFF273500),
                  ),
                  onPressed: onBackToPractice,
                  child: const Text('去做练习'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
