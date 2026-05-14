import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/achievement.dart';
import 'package:calc_master/core/models/child_profile.dart';
import 'package:calc_master/core/models/profile_me_summary.dart';
import 'package:calc_master/core/services/local_profile_me_service.dart';
import 'package:calc_master/features/achievements/achievements_page.dart';
import 'package:calc_master/features/profile/add_profile_page.dart';
import 'package:calc_master/features/profile/about_page.dart';
import 'package:calc_master/features/profile/profile_avatar_art.dart';
import 'package:calc_master/features/profile/feedback_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  Future<ProfileMeSummary>? _summaryFuture;
  String? _summaryProfileId;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() {
      ref.read(profileSessionProvider.notifier).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(checkInRefreshSignalProvider, (_, __) {
      Future<void>.microtask(() {
        if (!mounted) {
          return;
        }
        setState(() {
          _summaryFuture = null;
        });
      });
    });

    final session = ref.watch(profileSessionProvider);
    final activeProfile = session.activeProfile;
    final tokens = calcMasterTokens(context);

    if ((!session.isInitialized || session.isLoading) &&
        activeProfile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (activeProfile == null) {
      return const Center(child: Text('请先创建儿童档案'));
    }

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
        child: FutureBuilder<ProfileMeSummary>(
          future: _summaryFor(activeProfile.profileId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _ProfileHero(
                            displayName: activeProfile.displayName,
                            gradeLabel: activeProfile.gradeLevel.label,
                            level: 1,
                            avatarIndex: activeProfile.avatarIndex,
                          ),
                          const SizedBox(height: 28),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: tokens.panelSurfaceHighest,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              '个人中心数据加载失败：${snapshot.error}',
                              style: TextStyle(color: tokens.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            final summary = snapshot.data ??
                const ProfileMeSummary(
                  practiceDays: 0,
                  totalExperience: 0,
                  level: 1,
                  levelLabel: '新手',
                  achievements: <ProfileAchievement>[],
                  endlessBestCompletedCount: null,
                );

            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProfileHero(
                          displayName: activeProfile.displayName,
                          gradeLabel: activeProfile.gradeLevel.label,
                          level: summary.level,
                          avatarIndex: activeProfile.avatarIndex,
                        ),
                        const SizedBox(height: 28),
                        _SummaryGrid(
                          practiceDays: summary.practiceDays,
                          totalExperience: summary.totalExperience,
                          endlessBestCompletedCount:
                              summary.endlessBestCompletedCount,
                        ),
                        const SizedBox(height: 28),
                        _AchievementsSection(
                            achievements: summary.achievements),
                        const SizedBox(height: 28),
                        _AccountSection(
                          session: session,
                          activeProfileId: activeProfile.profileId,
                          onSelect: _confirmAndSelectProfile,
                          onAddProfile: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AddProfilePage(),
                              ),
                            );
                            if (mounted) {
                              setState(() {});
                            }
                          },
                        ),
                        const SizedBox(height: 28),
                        _SettingsSection(
                          onOpenAbout: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AboutPage(),
                              ),
                            );
                          },
                          onOpenFeedback: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const FeedbackPage(),
                              ),
                            );
                          },
                          onLogout: () async {
                            await ref
                                .read(authNotifierProvider.notifier)
                                .logout();
                            if (!context.mounted) {
                              return;
                            }
                            context.go('/login');
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<ProfileMeSummary> _summaryFor(String profileId) {
    if (_summaryFuture != null && _summaryProfileId == profileId) {
      return _summaryFuture!;
    }

    _summaryProfileId = profileId;
    _summaryFuture = LocalProfileMeService(
      db: ref.read(localDatabaseProvider),
      profileId: profileId,
    ).getSummary();
    return _summaryFuture!;
  }

  Future<void> _confirmAndSelectProfile(ChildProfile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final tokens = calcMasterTokens(dialogContext);
        return AlertDialog(
          backgroundColor: tokens.panelSurfaceHighest,
          title: const Text('确认切换档案'),
          content: Text('将当前练习档案切换为“${profile.displayName}”？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('确认切换'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    await ref.read(profileSessionProvider.notifier).selectProfile(
          profile.profileId,
        );
    if (mounted) {
      setState(() {});
    }
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.displayName,
    required this.gradeLabel,
    required this.level,
    required this.avatarIndex,
  });

  final String displayName;
  final String gradeLabel;
  final int level;
  final int avatarIndex;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileAvatarArt(
          avatarIndex: avatarIndex,
          size: 96,
          isSelected: true,
          showBadge: true,
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName.toUpperCase(),
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontSize: 42,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  gradeLabel,
                  style: TextStyle(
                    color: const Color(0xFFC7BFFF),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: tokens.panelSurfaceHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '等级：Lv $level',
                    style: const TextStyle(
                      color: Color(0xFFC7BFFF),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  const _SummaryGrid({
    required this.practiceDays,
    required this.totalExperience,
    required this.endlessBestCompletedCount,
  });

  final int practiceDays;
  final int totalExperience;
  final int? endlessBestCompletedCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            eyebrow: '累计学习',
            value: '$practiceDays',
            suffix: '天',
            icon: Icons.calendar_today_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryTile(
            eyebrow: '累计经验',
            value: _formatNumber(totalExperience),
            suffix: '分',
            icon: Icons.bolt_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryTile(
            eyebrow: '无限纪录',
            value: endlessBestCompletedCount?.toString() ?? '暂无',
            suffix: endlessBestCompletedCount == null ? '' : '题',
            icon: Icons.all_inclusive_rounded,
          ),
        ),
      ],
    );
  }

  String _formatNumber(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final reverseIndex = text.length - i;
      buffer.write(text[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.eyebrow,
    required this.value,
    required this.suffix,
    required this.icon,
  });

  final String eyebrow;
  final String value;
  final String suffix;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      height: 128,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tokens.readableTintSurface,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: Icon(icon,
                size: 56, color: Colors.white.withValues(alpha: 0.08)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow,
                style: TextStyle(
                  color: tokens.textFaint,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: TextStyle(
                          color: tokens.accentLime,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (suffix.isNotEmpty)
                        TextSpan(
                          text: ' $suffix',
                          style: TextStyle(
                            color: tokens.textFaint,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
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

class _AchievementsSection extends StatelessWidget {
  const _AchievementsSection({
    required this.achievements,
  });

  final List<ProfileAchievement> achievements;

  @override
  Widget build(BuildContext context) {
    final sortedAchievements = [...achievements]
      ..sort((a, b) => b.unlockedAt.compareTo(a.unlockedAt));
    final visibleAchievements = sortedAchievements.isEmpty
        ? const <ProfileAchievement>[]
        : sortedAchievements.take(3).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: '获得成就',
          actionLabel: '查看全部',
          onActionTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const AchievementsPage(),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(3, (index) {
            final achievement = index < visibleAchievements.length
                ? visibleAchievements[index]
                : null;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 2 ? 0 : 12),
                child: _AchievementCard(
                  achievement: achievement,
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    required this.achievement,
  });

  final ProfileAchievement? achievement;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final isEmpty = achievement == null;
    final foreground = isEmpty ? tokens.textFaint : tokens.accentLime;
    final background =
        isEmpty ? tokens.panelSurfaceHigh : tokens.panelSurfaceHigh;

    return Container(
      height: 108,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: tokens.softBorder.withValues(alpha: 0.18)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: (isEmpty ? tokens.panelSurfaceHighest : tokens.accentLime)
                  .withValues(alpha: isEmpty ? 0.8 : 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _iconForAchievement(achievement?.icon),
              color: foreground,
              size: 20,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isEmpty ? '未解锁' : achievement?.name ?? '',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isEmpty ? tokens.textFaint : tokens.textPrimary,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForAchievement(String? icon) {
    switch (icon) {
      case 'school':
        return Icons.school_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'timer':
        return Icons.timer_rounded;
      case 'workspace_premium':
        return Icons.workspace_premium_rounded;
      case 'calculate':
        return Icons.calculate_rounded;
      case 'upgrade':
        return Icons.upgrade_rounded;
      default:
        return Icons.workspace_premium_rounded;
    }
  }
}

class _AccountSection extends StatelessWidget {
  const _AccountSection({
    required this.session,
    required this.activeProfileId,
    required this.onSelect,
    required this.onAddProfile,
  });

  final ProfileSessionState session;
  final String activeProfileId;
  final Future<void> Function(ChildProfile profile) onSelect;
  final VoidCallback onAddProfile;

  @override
  Widget build(BuildContext context) {
    final others = session.profiles
        .where((item) => item.profileId != activeProfileId)
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(title: '切换账户'),
        const SizedBox(height: 16),
        if (session.activeProfile != null)
          _AccountRow.active(profile: session.activeProfile!),
        for (final profile in others) ...[
          const SizedBox(height: 8),
          _AccountRow(
            profile: profile,
            onSwitchTap: () => onSelect(profile),
          ),
        ],
        const SizedBox(height: 12),
        _AddAccountCard(onTap: onAddProfile),
      ],
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({
    required this.profile,
    this.onSwitchTap,
  }) : isActive = false;

  const _AccountRow.active({
    required this.profile,
  })  : onSwitchTap = null,
        isActive = true;

  final ChildProfile profile;
  final VoidCallback? onSwitchTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final displayName = profile.displayName;
    final avatarIndex = profile.avatarIndex;

    return Material(
      color: isActive ? tokens.panelSurfaceHigh : tokens.readableTintSurface,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: isActive
              ? Border(left: BorderSide(color: tokens.accentLime, width: 4))
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              clipBehavior: Clip.none,
              decoration: const BoxDecoration(),
              child: ProfileAvatarArt(
                avatarIndex: avatarIndex,
                size: 40,
                isSelected: isActive,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isActive ? '当前在线' : profile.gradeLevel.label,
                    style: TextStyle(
                      color: tokens.textFaint,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (isActive)
              Icon(
                Icons.check_circle_rounded,
                color: tokens.accentLime,
              )
            else
              IconButton(
                onPressed: onSwitchTap,
                tooltip: '切换到$displayName',
                icon: Icon(
                  Icons.swap_horiz_rounded,
                  color: tokens.textFaint,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddAccountCard extends StatelessWidget {
  const _AddAccountCard({
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: tokens.softBorder.withValues(alpha: 0.3)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_rounded,
                  color: tokens.accentLime, size: 18),
              const SizedBox(width: 8),
              Text(
                '添加新档案',
                style: TextStyle(
                  color: tokens.accentLime,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.onOpenAbout,
    required this.onOpenFeedback,
    required this.onLogout,
  });

  final VoidCallback onOpenAbout;
  final VoidCallback onOpenFeedback;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SettingsRow(
          icon: Icons.info_outline_rounded,
          title: '关于我们',
          onTap: onOpenAbout,
        ),
        const SizedBox(height: 16),
        _SettingsRow(
          icon: Icons.edit_note_rounded,
          title: '意见反馈',
          onTap: onOpenFeedback,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: onLogout,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFFFB4AB),
              side: const BorderSide(color: Color(0x3393000A)),
              backgroundColor: const Color(0x1A93000A),
            ),
            child: const Text('退出登录'),
          ),
        ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tokens.readableTintSurface,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFFC7BFFF)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: tokens.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: tokens.textFaint,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.8,
          ),
        ),
        const Spacer(),
        if (actionLabel != null)
          GestureDetector(
            onTap: onActionTap,
            child: Text(
              actionLabel!,
              style: const TextStyle(
                color: Color(0xFFC7BFFF),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}
