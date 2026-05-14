import 'package:calc_master/app/theme_tokens.dart';
import 'package:flutter/material.dart';

class QuickModeSection extends StatelessWidget {
  const QuickModeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '快捷开始',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _QuickModeTile(
                title: '自由练习',
                icon: Icons.menu_book_rounded,
                accentColor: colors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickModeTile(
                title: '闯关模式',
                icon: Icons.stars_rounded,
                accentColor: colors.secondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _QuickModeTile(
                title: '无限模式',
                icon: Icons.auto_awesome_rounded,
                accentColor: colors.tertiary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickModeTile extends StatelessWidget {
  const _QuickModeTile({
    required this.title,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tokens = calcMasterTokens(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      decoration: BoxDecoration(
        color: tokens.softSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: tokens.softBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: tokens.shadowColor,
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: accentColor),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
