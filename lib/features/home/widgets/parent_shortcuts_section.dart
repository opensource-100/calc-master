import 'package:flutter/material.dart';

class ParentShortcutsSection extends StatelessWidget {
  const ParentShortcutsSection({
    super.key,
    required this.onOpenWorksheetBuilder,
    required this.onOpenAiAssistant,
  });

  final VoidCallback onOpenWorksheetBuilder;
  final VoidCallback onOpenAiAssistant;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '家长助手',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        _ParentShortcutCard(
          title: '生成打印练习',
          subtitle: '30 秒生成一份可打印口算题单',
          onTap: onOpenWorksheetBuilder,
        ),
        const SizedBox(height: 12),
        _ParentShortcutCard(
          title: 'AI 制定练习方案',
          subtitle: '描述孩子问题，后续自动生成学习建议',
          onTap: onOpenAiAssistant,
        ),
      ],
    );
  }
}

class _ParentShortcutCard extends StatelessWidget {
  const _ParentShortcutCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
