import 'package:calc_master/core/models/home_dashboard_data.dart';
import 'package:calc_master/shared/widgets/app_icon.dart';
import 'package:calc_master/shared/widgets/section_card.dart';
import 'package:flutter/material.dart';

class TodayPracticeCard extends StatelessWidget {
  const TodayPracticeCard({
    super.key,
    required this.todayPractice,
    required this.onStartTodayPractice,
    required this.onContinueLevelMode,
  });

  final HomeTodayPractice todayPractice;
  final VoidCallback onStartTodayPractice;
  final VoidCallback onContinueLevelMode;

  String get _modeIconName {
    switch (todayPractice.mode) {
      case 'level_mode':
        return 'level_mode';
      case 'free_practice':
      default:
        return 'free_practice';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SectionCard(
      tone: SectionCardTone.emphasis,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionCardHeader(
            eyebrow: '闯关主线',
            title: '今日闯关',
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AppIcon.home(_modeIconName, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '当前主线 · ${_extractLevelLabel(todayPractice.pendingLabel)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '继续当前关卡',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '继续${todayPractice.pendingLabel}，拿下下一颗星。',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: onContinueLevelMode,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 60),
                  textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: const Text('继续闯关'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: onStartTodayPractice,
                icon: const AppIcon.home('free_practice', size: 18),
                label: const Text('自由练习'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _extractLevelLabel(String pendingLabel) {
    final match = RegExp(r'第\s*(\d+)\s*关').firstMatch(pendingLabel);
    if (match != null) {
      return '第 ${match.group(1)} 关';
    }
    return pendingLabel;
  }
}
