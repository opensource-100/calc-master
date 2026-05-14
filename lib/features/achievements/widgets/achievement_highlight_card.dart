import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/achievement_wall.dart';
import 'package:calc_master/features/achievements/achievement_visuals.dart';
import 'package:flutter/material.dart';

class AchievementHighlightCard extends StatelessWidget {
  const AchievementHighlightCard({
    super.key,
    required this.sectionId,
    required this.achievement,
  });

  final String sectionId;
  final AchievementWallMajorCard achievement;

  Color _accentColor(CalcMasterThemeTokens tokens) {
    switch (sectionId) {
      case 'habits':
        return tokens.accentLime;
      case 'progress':
        return const Color(0xFFC7BFFF);
      case 'challenges':
        return const Color(0xFFFFD7C3);
      default:
        return tokens.accentLime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final accent = _accentColor(tokens);
    final progress = achievement.progressValue ?? _parseProgress(achievement.statusText);
    final isUnlocked =
        achievement.isUnlocked ||
        achievement.status == 'unlocked' ||
        achievement.tone == 'active';
    final ghostIcon = iconForAchievement(achievementSectionGhostIcon(sectionId));

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tokens.panelSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUnlocked ? accent.withValues(alpha: 0.22) : Colors.white.withValues(alpha: 0.06),
        ),
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.22),
                  blurRadius: 28,
                  spreadRadius: -5,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.05),
                  blurRadius: 2,
                  offset: const Offset(1, 1),
                  spreadRadius: -1,
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          Positioned(
            top: 8,
            right: 8,
            child: IgnorePointer(
              child: Icon(
                ghostIcon,
                size: 72,
                color: Colors.white.withValues(alpha: isUnlocked ? 0.10 : 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: tokens.panelSurfaceHigh,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: accent.withValues(alpha: 0.22)),
                  ),
                  child: Icon(
                    iconForAchievement(achievement.icon),
                    color: isUnlocked ? accent : tokens.textFaint,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (achievement.layout == 'progress' && progress != null) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                achievement.name,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: isUnlocked ? tokens.textPrimary : tokens.textSecondary,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              achievement.statusText,
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: tokens.textMuted,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            minHeight: 6,
                            value: progress,
                            backgroundColor: Colors.white.withValues(alpha: 0.06),
                            valueColor: AlwaysStoppedAnimation<Color>(accent),
                          ),
                        ),
                      ] else if (isUnlocked) ...[
                        Text(
                          achievement.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: isUnlocked ? tokens.textPrimary : tokens.textSecondary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          achievement.subtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: tokens.textMuted,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            achievement.rewardText,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: accent,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                          ),
                        ),
                      ] else ...[
                        Text(
                          achievement.name,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: isUnlocked ? tokens.textPrimary : tokens.textSecondary,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          achievement.subtitle,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: tokens.textMuted,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double? _parseProgress(String value) {
    final parts = value.split('/');
    if (parts.length != 2) {
      return null;
    }
    final current = double.tryParse(parts[0].replaceAll(RegExp(r'[^0-9.]'), ''));
    final target = double.tryParse(parts[1].replaceAll(RegExp(r'[^0-9.]'), ''));
    if (current == null || target == null || target <= 0) {
      return null;
    }
    return (current / target).clamp(0, 1);
  }
}
