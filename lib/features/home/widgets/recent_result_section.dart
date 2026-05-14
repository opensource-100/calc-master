import 'package:calc_master/core/models/home_dashboard_data.dart';
import 'package:flutter/material.dart';

class RecentResultSection extends StatelessWidget {
  const RecentResultSection({
    super.key,
    required this.recentResult,
    required this.onViewHistory,
  });

  final HomeRecentResult recentResult;
  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '最近成绩',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ResultMetric(
                    label: '正确率',
                    value: '${(recentResult.accuracy * 100).round()}%',
                  ),
                ),
                Expanded(
                  child: _ResultMetric(
                    label: '平均速度',
                    value: '${recentResult.averageSeconds.toStringAsFixed(1)} 秒',
                  ),
                ),
                Expanded(
                  child: _ResultMetric(
                    label: '答对题数',
                    value: '${recentResult.correctCount} 题',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: onViewHistory,
                child: const Text('查看历史记录'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
