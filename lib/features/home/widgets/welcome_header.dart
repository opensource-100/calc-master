import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/child_profile.dart';
import 'package:calc_master/core/models/home_dashboard_data.dart';
import 'package:calc_master/shared/widgets/app_icon.dart';
import 'package:flutter/material.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({
    super.key,
    required this.profile,
    required this.summary,
    required this.todayPractice,
    this.profiles = const [],
    this.activeProfileId,
    this.onProfileSelected,
    this.onCheckInTap,
    this.showCheckInReminder = false,
  });

  final HomeProfile profile;
  final HomeSummary summary;
  final HomeTodayPractice todayPractice;
  final List<ChildProfile> profiles;
  final String? activeProfileId;
  final ValueChanged<String>? onProfileSelected;
  final VoidCallback? onCheckInTap;
  final bool showCheckInReminder;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final textScaler = MediaQuery.textScalerOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact =
            constraints.maxWidth < 360 || textScaler.scale(1) > 1.25;

        return Container(
          padding: EdgeInsets.all(isCompact ? 14 : 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                tokens.heroBackground,
                Colors.white,
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: tokens.softBorder),
            boxShadow: [
              BoxShadow(
                color: tokens.shadowColor,
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isCompact)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeaderTextBlock(
                      profile: profile,
                      summary: summary,
                      onCheckInTap: onCheckInTap,
                      showCheckInReminder: showCheckInReminder,
                    ),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _HeaderTextBlock(
                        profile: profile,
                        summary: summary,
                        onCheckInTap: onCheckInTap,
                        showCheckInReminder: showCheckInReminder,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 12),
              _ProfileSwitcher(
                profiles: profiles,
                activeProfileId: activeProfileId ?? profile.profileId,
                onProfileSelected: onProfileSelected,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderTextBlock extends StatelessWidget {
  const _HeaderTextBlock({
    required this.profile,
    required this.summary,
    this.onCheckInTap,
    required this.showCheckInReminder,
  });

  final HomeProfile profile;
  final HomeSummary summary;
  final VoidCallback? onCheckInTap;
  final bool showCheckInReminder;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                '家庭学习面板',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            if (onCheckInTap != null) ...[
              const SizedBox(width: 12),
              _CheckInShortcut(
                onTap: onCheckInTap!,
                showReminder: showCheckInReminder,
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${profile.displayName} · ${profile.gradeLevel.label}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                value: '${summary.streakDays}',
                label: '学习天数',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                value: '${summary.totalSolved}',
                label: '完成题数',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                value: '${summary.totalStars}',
                label: '累计星数',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CheckInShortcut extends StatelessWidget {
  const _CheckInShortcut({
    required this.onTap,
    required this.showReminder,
  });

  final VoidCallback onTap;
  final bool showReminder;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton.filledTonal(
          onPressed: onTap,
          icon: const AppIcon.home(
            'check_in_calendar',
            size: 24,
          ),
          tooltip: '查看签到日历',
        ),
        if (showReminder)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              key: const Key('check-in-reminder-dot'),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: colors.error,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: tokens.readableTintSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.softBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _ProfileSwitcher extends StatelessWidget {
  const _ProfileSwitcher({
    required this.profiles,
    required this.activeProfileId,
    required this.onProfileSelected,
  });

  final List<ChildProfile> profiles;
  final String activeProfileId;
  final ValueChanged<String>? onProfileSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final hasSwitcher = profiles.length > 1 && onProfileSelected != null;
    if (!hasSwitcher) {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: PopupMenuButton<String>(
        tooltip: '切换档案',
        initialValue: activeProfileId,
        onSelected: onProfileSelected,
        itemBuilder: (context) => profiles
            .map(
              (item) => PopupMenuItem<String>(
                value: item.profileId,
                child: _ProfileMenuItem(
                  displayName: item.displayName,
                  gradeLabel: item.gradeLevel.label,
                  selected: item.profileId == activeProfileId,
                ),
              ),
            )
            .toList(growable: false),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: tokens.readableTintSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tokens.softBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AppIcon.home('profile_switch', size: 20),
              const SizedBox(width: 8),
              Text(
                '当前档案',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(width: 6),
              Text(
                '切换',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.displayName,
    required this.gradeLabel,
    required this.selected,
  });

  final String displayName;
  final String gradeLabel;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            '$displayName · $gradeLabel',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (selected) ...[
          const SizedBox(width: 10),
          Icon(
            Icons.check_rounded,
            size: 18,
            color: colors.primary,
          ),
        ],
      ],
    );
  }
}
