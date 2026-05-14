import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/home_dashboard_data.dart';
import 'package:flutter/material.dart';

class GrowthSummarySection extends StatelessWidget {
  const GrowthSummarySection({
    super.key,
    required this.summary,
  });

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '成长摘要',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  Icons.workspace_premium_rounded,
                  color: colors.tertiary,
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '像收集贴纸一样，慢慢把今天的小进步攒起来。',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: [
                Icon(Icons.stars_rounded, color: colors.primary, size: 18),
                Icon(Icons.favorite_rounded, color: colors.tertiary, size: 16),
                Icon(Icons.park_rounded, color: colors.secondary, size: 18),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _GrowthChip(label: '连续签到', value: '${summary.streakDays} 天'),
                _GrowthChip(label: '累计完成', value: '${summary.totalSolved} 题'),
                _GrowthChip(label: '最近成就', value: summary.latestAchievement),
                _GrowthChip(
                  label: '无限纪录',
                  value: summary.endlessBestCompletedCount == null
                      ? '暂无'
                      : '${summary.endlessBestCompletedCount} 题',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _GrowthChip extends StatelessWidget {
  const _GrowthChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tokens.growthChipBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.softBorder, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
