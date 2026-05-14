import 'dart:ui';

import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/unlocked_achievement.dart';
import 'package:calc_master/features/achievements/achievement_visuals.dart';
import 'package:flutter/material.dart';

class AchievementUnlockOverlay extends StatelessWidget {
  const AchievementUnlockOverlay({
    super.key,
    required this.achievements,
  });

  final List<UnlockedAchievement> achievements;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 640),
        decoration: BoxDecoration(
          color: const Color(0xE61E182D),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0x1AFFFFFF)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x266A5FC1),
              blurRadius: 80,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 2,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Color(0x80C2EF4E),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 18),
                  child: Column(
                    children: [
                      Text(
                        '解锁成就！',
                        textAlign: TextAlign.center,
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                      ),
                      const SizedBox(height: 16),
                      _SummaryBadge(count: achievements.length),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                    child: Column(
                      children: achievements
                          .map(
                            (achievement) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _AchievementCard(achievement: achievement),
                            ),
                          )
                          .toList(growable: false),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 22),
                  decoration: const BoxDecoration(
                    color: Color(0x80110B1F),
                    border: Border(
                      top: BorderSide(color: Color(0x0DFFFFFF)),
                    ),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: tokens.accentLime,
                            foregroundColor: const Color(0xFF273500),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 3.2,
                                ),
                          ),
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('太棒了'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: tokens.accentLime,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '成就已确认存入实验室档案',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: tokens.textFaint,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                          ),
                        ],
                      ),
                    ],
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

class _SummaryBadge extends StatelessWidget {
  const _SummaryBadge({
    required this.count,
  });

  final int count;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: tokens.accentLime.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.accentLime.withValues(alpha: 0.24)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '已解锁成就',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: const Color(0xFFC4C9B0),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count 枚新成就',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: tokens.accentLime,
                        fontWeight: FontWeight.w900,
                      ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.auto_awesome_rounded,
            color: tokens.accentLime,
            size: 30,
          ),
        ],
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    required this.achievement,
  });

  final UnlockedAchievement achievement;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0x4D383147),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x0DFFFFFF)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: tokens.panelSurfaceHigh,
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: tokens.accentLime.withValues(alpha: 0.18)),
            ),
            child: Icon(
              iconForAchievement(achievement.icon),
              color: tokens.accentLime,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  achievement.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: tokens.accentLime,
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  achievement.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFC4C9B0),
                        height: 1.4,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'NEW ACHIEVEMENT',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: tokens.accentLime.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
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
