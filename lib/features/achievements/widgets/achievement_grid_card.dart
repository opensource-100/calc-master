import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/models/achievement_wall.dart';
import 'package:calc_master/features/achievements/achievement_visuals.dart';
import 'package:flutter/material.dart';

class AchievementGridCard extends StatelessWidget {
  const AchievementGridCard({
    super.key,
    required this.sectionId,
    required this.achievement,
  });

  final String sectionId;
  final AchievementWallItem achievement;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final isUnlocked =
        achievement.isUnlocked ||
        achievement.status == 'unlocked' ||
        achievement.tone == 'active';
    final accent = _accentColor(sectionId, tokens);

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: BoxDecoration(
        color: tokens.panelSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isUnlocked
              ? accent.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.06),
        ),
        boxShadow: isUnlocked
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.26),
                  blurRadius: 24,
                  spreadRadius: -3,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.04),
                  blurRadius: 2,
                  offset: const Offset(1, 1),
                  spreadRadius: -1,
                ),
              ]
            : null,
      ),
      child: Opacity(
        opacity: isUnlocked ? 1 : 0.42,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              iconForAchievement(achievement.icon),
              color: isUnlocked ? accent : tokens.textFaint,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              achievement.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isUnlocked ? tokens.textPrimary : tokens.textSecondary,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              achievement.statusText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isUnlocked ? tokens.textMuted : tokens.textFaint,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Color _accentColor(String category, CalcMasterThemeTokens tokens) {
    switch (category) {
      case 'habits':
        return tokens.accentLime;
      case 'progress':
        return const Color(0xFFC7BFFF);
      case 'challenges':
        return const Color(0xFFFFB287);
      default:
        return tokens.accentLime;
    }
  }
}
