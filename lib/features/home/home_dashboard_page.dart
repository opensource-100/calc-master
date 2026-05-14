import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/child_profile.dart';
import 'package:calc_master/core/models/home_dashboard_data.dart';
import 'package:flutter/material.dart';

class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({
    super.key,
    required this.dashboardData,
    this.profiles = const [],
    this.activeProfileId,
    this.onProfileSelected,
    required this.onStartTodayPractice,
    required this.onContinueLevelMode,
    required this.onViewHistory,
    required this.onOpenWorksheetBuilder,
    required this.onOpenGrowthReport,
    required this.onCheckInTap,
    required this.onRefresh,
    this.showCheckInReminder = false,
  });

  final HomeDashboardData dashboardData;
  final List<ChildProfile> profiles;
  final String? activeProfileId;
  final ValueChanged<String>? onProfileSelected;
  final VoidCallback onStartTodayPractice;
  final VoidCallback onContinueLevelMode;
  final VoidCallback onViewHistory;
  final VoidCallback onOpenWorksheetBuilder;
  final VoidCallback onOpenGrowthReport;
  final VoidCallback onCheckInTap;
  final Future<void> Function() onRefresh;
  final bool showCheckInReminder;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final profile = dashboardData.profile;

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
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _HomeGridPainter(
                  color: tokens.accentPurple.withValues(alpha: 0.10)),
            ),
          ),
          Positioned(
            top: -48,
            right: -24,
            child: _BlurOrb(
              color: tokens.accentLime.withValues(alpha: 0.08),
              size: 180,
            ),
          ),
          RefreshIndicator(
            onRefresh: onRefresh,
            notificationPredicate: (_) => true,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TopBar(
                          profile: profile,
                          profiles: profiles,
                          activeProfileId: activeProfileId,
                          onProfileSelected: onProfileSelected,
                        ),
                        const SizedBox(height: 16),
                        _WelcomeSection(
                          displayName: profile.displayName,
                          streakDays: dashboardData.summary.streakDays,
                          onCheckInTap: onCheckInTap,
                          showCheckInReminder: showCheckInReminder,
                        ),
                        const SizedBox(height: 16),
                        _PrimaryActionCard(
                          title: '闯关模式',
                          currentLevel:
                              dashboardData.todayPractice.currentLevel,
                          totalLevels: dashboardData.todayPractice.totalLevels,
                          onPressed:
                              dashboardData.todayPractice.mode == 'level_mode'
                                  ? onContinueLevelMode
                                  : onStartTodayPractice,
                        ),
                        const SizedBox(height: 16),
                        _ProgressOverview(
                          streakDays: dashboardData.summary.streakDays,
                          totalSolved: dashboardData.summary.totalSolved,
                          accuracy: dashboardData.recentResult.accuracy,
                        ),
                        const SizedBox(height: 16),
                        _ParentToolsSection(
                          onViewHistory: onViewHistory,
                          onOpenWorksheetBuilder: onOpenWorksheetBuilder,
                          onOpenGrowthReport: onOpenGrowthReport,
                        ),
                        const SizedBox(height: 24),
                      ],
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.profile,
    required this.profiles,
    required this.activeProfileId,
    required this.onProfileSelected,
  });

  final HomeProfile profile;
  final List<ChildProfile> profiles;
  final String? activeProfileId;
  final ValueChanged<String>? onProfileSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final profileOptions = profiles.isEmpty
        ? [
            ChildProfile(
              profileId: profile.profileId,
              displayName: profile.displayName,
              gradeLevel: profile.gradeLevel,
            ),
          ]
        : profiles;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.panelSurface.withValues(alpha: 0.88),
        border: Border.all(color: tokens.softBorder.withValues(alpha: 0.20)),
        boxShadow: [tokens.surfaceShadow],
      ),
      child: Row(
        children: [
          Text(
            '家庭口算',
            style: TextStyle(
              color: tokens.accentLime,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const Spacer(),
          PopupMenuButton<String>(
            tooltip: '切换档案',
            color: tokens.panelSurfaceHigh,
            surfaceTintColor: Colors.transparent,
            onSelected: onProfileSelected,
            itemBuilder: (context) {
              return profileOptions
                  .map(
                    (item) => PopupMenuItem<String>(
                      value: item.profileId,
                      child: Text(
                          '${item.displayName} · ${item.gradeLevel.label}'),
                    ),
                  )
                  .toList();
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.transparent,
              ),
              child: Icon(
                activeProfileId == null
                    ? Icons.swap_horiz_rounded
                    : Icons.switch_account_rounded,
                color: tokens.textFaint,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeSection extends StatelessWidget {
  const _WelcomeSection({
    required this.displayName,
    required this.streakDays,
    required this.onCheckInTap,
    required this.showCheckInReminder,
  });

  final String displayName;
  final int streakDays;
  final VoidCallback onCheckInTap;
  final bool showCheckInReminder;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '欢迎回来',
                style: TextStyle(
                  color: const Color(0xFFC7BFFF),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '你好, $displayName',
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: onCheckInTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _MetricBadge(
                icon: Icons.local_fire_department,
                iconColor: tokens.accentLime,
                value: '$streakDays',
                unit: '天',
                valueColor: tokens.accentLime,
              ),
              if (showCheckInReminder)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    key: const Key('check-in-reminder-dot'),
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6B6B),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricBadge extends StatelessWidget {
  const _MetricBadge({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.unit,
    required this.valueColor,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String unit;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.readableTintSurface,
        borderRadius: BorderRadius.circular(tokens.radiusStandard),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            unit,
            style: TextStyle(
              color: tokens.textFaint,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryActionCard extends StatelessWidget {
  const _PrimaryActionCard({
    required this.title,
    required this.currentLevel,
    required this.totalLevels,
    required this.onPressed,
  });

  final String title;
  final int currentLevel;
  final int totalLevels;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final borderRadius = BorderRadius.circular(tokens.radiusComfortable);

    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(tokens.heroBackground, tokens.panelSurfaceHigh, 0.28)!,
            Color.lerp(tokens.accentPurple, tokens.backgroundDeep, 0.78)!,
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: tokens.shadowColor.withValues(alpha: 0.65),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.02),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: -24,
            top: -24,
            child: IgnorePointer(
              child: _BlurOrb(
                color: tokens.accentLime.withValues(alpha: 0.14),
                size: 132,
              ),
            ),
          ),
          Positioned(
            left: -18,
            bottom: -36,
            child: IgnorePointer(
              child: _BlurOrb(
                color: tokens.accentPurple.withValues(alpha: 0.14),
                size: 120,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '推荐模式',
                    style: TextStyle(
                      color: tokens.accentLime,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _MetaTag(
                        icon: Icons.grade_rounded,
                        label: '关卡 $currentLevel/$totalLevels'),
                    const SizedBox(width: 12),
                    const _MetaTag(icon: Icons.bolt_rounded, label: '连续挑战'),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: tokens.accentLime,
                      foregroundColor: const Color(0xFF273500),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(tokens.radiusStandard),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          '立即闯关',
                          style: TextStyle(color: Color(0xFF273500)),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.play_arrow_rounded,
                            color: Color(0xFF273500)),
                      ],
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

class _MetaTag extends StatelessWidget {
  const _MetaTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: tokens.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: tokens.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressOverview extends StatelessWidget {
  const _ProgressOverview({
    required this.streakDays,
    required this.totalSolved,
    required this.accuracy,
  });

  final int streakDays;
  final int totalSolved;
  final double accuracy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: calcMasterTokens(context).readableTintSurface,
        borderRadius:
            BorderRadius.circular(calcMasterTokens(context).radiusComfortable),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SectionLabel(title: '学习概览'),
              Icon(Icons.insights_rounded,
                  color: calcMasterTokens(context).textFaint, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: '连续签到',
                  value: '$streakDays',
                  unit: '天',
                  valueColor: calcMasterTokens(context).accentLime,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: '完成题数',
                  value: _formatNumber(totalSolved),
                  unit: '道',
                  valueColor: const Color(0xFFC7BFFF),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatTile(
                  label: '近期准确率',
                  value: '${(accuracy * 100).round()}',
                  unit: '%',
                  valueColor: calcMasterTokens(context).accentLime,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatNumber(int value) {
    final raw = value.toString();
    final chars = <String>[];
    for (int i = 0; i < raw.length; i++) {
      final indexFromEnd = raw.length - i;
      chars.add(raw[i]);
      if (indexFromEnd > 1 && indexFromEnd % 3 == 1) {
        chars.add(',');
      }
    }
    return chars.join();
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.valueColor,
  });

  final String label;
  final String value;
  final String unit;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: tokens.panelSurfaceHighest.withValues(alpha: 0.30),
        borderRadius: BorderRadius.circular(tokens.radiusStandard),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: tokens.textFaint,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  style: TextStyle(
                    color: valueColor,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 2),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  unit,
                  style: TextStyle(
                    color: tokens.textFaint,
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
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

class _ParentToolsSection extends StatelessWidget {
  const _ParentToolsSection({
    required this.onViewHistory,
    required this.onOpenWorksheetBuilder,
    required this.onOpenGrowthReport,
  });

  final VoidCallback onViewHistory;
  final VoidCallback onOpenWorksheetBuilder;
  final VoidCallback onOpenGrowthReport;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4),
          child: _SectionLabel(title: '家长工具'),
        ),
        const SizedBox(height: 10),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.8,
          children: [
            _ToolCard(
              icon: Icons.history,
              title: '练习历史',
              tint: const Color(0xFFC7BFFF),
              onTap: onViewHistory,
            ),
            _ToolCard(
              icon: Icons.edit_note,
              title: '自由练习',
              tint: const Color(0xFFC7BFFF),
              onTap: onOpenWorksheetBuilder,
            ),
            _ToolCard(
              icon: Icons.insert_chart_outlined,
              title: '成长报告',
              tint: const Color(0xFFFFB68E),
              onTap: onOpenGrowthReport,
            ),
          ],
        ),
      ],
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.icon,
    required this.title,
    required this.tint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusStandard),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: tokens.readableTintSurface,
            borderRadius: BorderRadius.circular(tokens.radiusStandard),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tokens.panelSurfaceHighest,
                  borderRadius: BorderRadius.circular(tokens.radiusStandard),
                ),
                child: Center(child: Icon(icon, size: 22, color: tint)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return Text(
      title,
      style: TextStyle(
        color: tokens.textFaint,
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.8,
      ),
    );
  }
}

class _BlurOrb extends StatelessWidget {
  const _BlurOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color,
              blurRadius: size * 0.55,
              spreadRadius: size * 0.08,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeGridPainter extends CustomPainter {
  const _HomeGridPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 40.0;
    for (double y = 2; y < size.height; y += spacing) {
      for (double x = 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HomeGridPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
