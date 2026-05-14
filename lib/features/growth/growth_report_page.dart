import 'dart:math' as math;

import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/growth_report.dart';
import 'package:calc_master/core/services/local_growth_report_service.dart';
import 'package:calc_master/features/results/wrong_notebook_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GrowthReportPage extends ConsumerStatefulWidget {
  const GrowthReportPage({super.key});

  @override
  ConsumerState<GrowthReportPage> createState() => _GrowthReportPageState();
}

class _GrowthReportPageState extends ConsumerState<GrowthReportPage> {
  Future<GrowthReport>? _reportFuture;

  @override
  void initState() {
    super.initState();
    final session = ref.read(profileSessionProvider);
    final profileId = session.activeProfile?.profileId ?? 'unknown';
    _reportFuture = LocalGrowthReportService(
      db: ref.read(localDatabaseProvider),
      profileId: profileId,
    ).getReport();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Scaffold(
      backgroundColor: tokens.backgroundBase,
      appBar: AppBar(
        backgroundColor: const Color(0xFF110B1F),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          color: const Color(0xFFC2EF4E),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text(
          '成长中心',
          style: TextStyle(
            color: Color(0xFFC2EF4E),
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.share_outlined, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
      body: FutureBuilder<GrowthReport>(
        future: _reportFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  '成长报告加载失败',
                  style: TextStyle(color: tokens.textPrimary),
                ),
              ),
            );
          }

          final report = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _OverviewSection(report: report),
                const SizedBox(height: 24),
                _TrendsSection(report: report),
                const SizedBox(height: 24),
                _StructureSection(report: report),
                const SizedBox(height: 24),
                _DiagnosisSection(report: report),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OverviewSection extends StatelessWidget {
  const _OverviewSection({required this.report});

  final GrowthReport report;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _OverviewCard(
          label: '累计学习',
          value: '${report.overview.totalLearningDays}',
          unit: '天',
        ),
        _OverviewCard(
          label: '连续签到',
          value: '${report.overview.currentCheckinStreak}',
          unit: '天',
        ),
        _OverviewCard(
          label: '总题量',
          value: '${report.overview.totalQuestions}',
          unit: '题',
        ),
        _OverviewCard(
          label: '总经验',
          value: '${report.overview.totalExperience}',
          unit: '经验',
        ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E182D),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFC2EF4E),
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      color: Color(0xFFC2EF4E),
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendsSection extends StatelessWidget {
  const _TrendsSection({required this.report});

  final GrowthReport report;

  @override
  Widget build(BuildContext context) {
    final latestAccuracy =
        report.trends.accuracyTrend.isEmpty ? 0 : report.trends.accuracyTrend.last;
    final latestSpeed =
        report.trends.speedTrend.isEmpty ? 0 : report.trends.speedTrend.last;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E182D),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x196A5FC1),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '趋势',
                style: TextStyle(
                  color: Color(0xFFE9DEFA),
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Container(width: 32, height: 4, color: const Color(0xFFC2EF4E)),
              const SizedBox(width: 6),
              Container(width: 8, height: 4, color: const Color(0xFF383147)),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            '最近30天练习量',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${report.trends.practiceCountChangePercent >= 0 ? '+' : ''}${report.trends.practiceCountChangePercent}%',
              style: const TextStyle(
                color: Color(0xFFC2EF4E),
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 96,
            child: _LineChart(
              values: report.trends.last30DaysPracticeCounts
                  .map((item) => item.toDouble())
                  .toList(growable: false),
              strokeColor: const Color(0xFFC2EF4E),
              fillColor: const Color(0x33C2EF4E),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _MiniTrendCard(
                  label: '正确率趋势',
                  value: '${latestAccuracy.toStringAsFixed(1)}%',
                  values: report.trends.accuracyTrend,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _MiniTrendCard(
                  label: '练习速度趋势',
                  value: '${latestSpeed.toStringAsFixed(1)}s/题',
                  values: report.trends.speedTrend,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniTrendCard extends StatelessWidget {
  const _MiniTrendCard({
    required this.label,
    required this.value,
    required this.values,
  });

  final String label;
  final String value;
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: const Color(0x4D383147),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _LineChart(
            values: values,
            strokeColor: const Color(0xFFC2EF4E),
            fillColor: Colors.transparent,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFE9DEFA),
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class _StructureSection extends StatelessWidget {
  const _StructureSection({required this.report});

  final GrowthReport report;

  @override
  Widget build(BuildContext context) {
    final mode = report.structure.modeDistribution;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E182D),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              _ModeDistributionChart(mode: mode),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LegendRow(
                      color: const Color(0xFFC2EF4E),
                      label: '闯关模式 ${mode.level}%',
                    ),
                    const SizedBox(height: 8),
                    _LegendRow(
                      color: const Color(0xFF6A5FC1),
                      label: '自由练习 ${mode.free}%',
                    ),
                    const SizedBox(height: 8),
                    _LegendRow(
                      color: const Color(0xFFFFB287),
                      label: '无限模式 ${mode.endless}%',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E182D),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              _ProgressRow(
                label: '关卡进度',
                trailing: '${report.structure.levelProgressPercent}%',
                value: report.structure.levelProgressPercent / 100,
              ),
              const SizedBox(height: 18),
              _ProgressRow(
                label:
                    '获得星数 (${report.structure.totalStars}/${report.structure.totalStarTarget})',
                trailing: '${report.structure.totalStars}',
                value: report.structure.totalStarTarget == 0
                    ? 0
                    : report.structure.totalStars /
                        report.structure.totalStarTarget,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.trailing,
    required this.value,
  });

  final String label;
  final String trailing;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              trailing,
              style: const TextStyle(
                color: Color(0xFFC2EF4E),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            minHeight: 6,
            value: value.clamp(0, 1),
            backgroundColor: const Color(0xFF383147),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFC2EF4E)),
          ),
        ),
      ],
    );
  }
}

class _DiagnosisSection extends StatelessWidget {
  const _DiagnosisSection({required this.report});

  final GrowthReport report;

  @override
  Widget build(BuildContext context) {
    final weakPoints = report.diagnosis.weakPoints.take(2).toList();
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E182D),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0x1AC2EF4E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0x1AC2EF4E)),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.biotech_outlined, color: Color(0xFFC2EF4E)),
                SizedBox(width: 8),
                Text(
                  '诊断报告',
                  style: TextStyle(
                    color: Color(0xFFE9DEFA),
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '高频错题',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: report.diagnosis.topWrongQuestions
                      .take(2)
                      .map(
                        (item) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF383147),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.expression,
                                style: const TextStyle(
                                  color: Color(0xFFFFB4AB),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                width: 1,
                                height: 16,
                                color: const Color(0x33444936),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                '错误${item.wrongCount}次',
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(growable: false),
                ),
                const SizedBox(height: 24),
                const Text(
                  '当前薄弱点',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Column(
                  children: [
                    for (var i = 0; i < weakPoints.length; i++) ...[
                      _WeakPointTile(label: weakPoints[i]),
                      if (i != weakPoints.length - 1) const SizedBox(height: 10),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(color: Color(0x33444936)),
                const SizedBox(height: 20),
                const Text(
                  '下一步建议练习',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFC2EF4E),
                      foregroundColor: const Color(0xFF273500),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const WrongNotebookPage(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.bolt,
                      color: Color(0xFF273500),
                    ),
                    label: Text(
                      '去攻克错题',
                      style: const TextStyle(
                        color: Color(0xFF273500),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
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

class _WeakPointTile extends StatelessWidget {
  const _WeakPointTile({
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2D273C),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.priority_high, color: Color(0xFFFFB287)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFFE9DEFA),
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeDistributionChart extends StatelessWidget {
  const _ModeDistributionChart({required this.mode});

  final GrowthModeDistribution mode;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: CustomPaint(
        painter: _DonutChartPainter(mode),
        child: const Center(
          child: Text(
            '占比',
            style: TextStyle(
              color: Color(0xFFE9DEFA),
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  _DonutChartPainter(this.mode);

  final GrowthModeDistribution mode;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    const strokeWidth = 10.0;
    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = const Color(0xFF383147);
    canvas.drawArc(rect.deflate(6), -math.pi / 2, math.pi * 2, false, basePaint);

    final segments = <(double, Color)>[
      (mode.level / 100, const Color(0xFFC2EF4E)),
      (mode.free / 100, const Color(0xFF6A5FC1)),
      (mode.endless / 100, const Color(0xFFFFB287)),
    ];
    var start = -math.pi / 2;
    for (final segment in segments) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth
        ..color = segment.$2;
      final sweep = math.pi * 2 * segment.$1;
      canvas.drawArc(rect.deflate(6), start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.mode != mode;
  }
}

class _LineChart extends StatelessWidget {
  const _LineChart({
    required this.values,
    required this.strokeColor,
    required this.fillColor,
  });

  final List<double> values;
  final Color strokeColor;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LineChartPainter(
        values: values,
        strokeColor: strokeColor,
        fillColor: fillColor,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.values,
    required this.strokeColor,
    required this.fillColor,
  });

  final List<double> values;
  final Color strokeColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFF1E182D);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      bgPaint,
    );

    if (values.length < 2) {
      return;
    }

    final minValue = values.reduce(math.min);
    final maxValue = values.reduce(math.max);
    final range = maxValue - minValue == 0 ? 1 : maxValue - minValue;
    final path = Path();

    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final normalized = (values[i] - minValue) / range;
      final y = size.height - normalized * (size.height - 10) - 5;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    if (fillColor.a > 0) {
      final fillPath = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        fillPath,
        Paint()..color = fillColor,
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.fillColor != fillColor;
  }
}
