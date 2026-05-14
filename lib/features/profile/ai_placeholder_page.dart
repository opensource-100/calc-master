import 'package:flutter/material.dart';

class AiPlaceholderPage extends StatelessWidget {
  const AiPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI 学习助手')),
      body: const Padding(
        padding: EdgeInsets.all(24),
        child: Text('描述孩子当前问题，后续版本将自动生成练习方案与学习计划。'),
      ),
    );
  }
}
