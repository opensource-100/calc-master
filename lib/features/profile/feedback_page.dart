import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:calc_master/core/services/local_feedback_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef FeedbackSubmitter = Future<void> Function(String content);

class FeedbackPage extends ConsumerStatefulWidget {
  const FeedbackPage({
    super.key,
    this.submitFeedback,
  });

  final FeedbackSubmitter? submitFeedback;

  @override
  ConsumerState<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends ConsumerState<FeedbackPage> {
  final TextEditingController _controller = TextEditingController();
  bool _isSubmitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final canSubmit = _controller.text.trim().isNotEmpty && !_isSubmitting;

    return Scaffold(
      backgroundColor: tokens.backgroundDeep,
      appBar: AppBar(
        backgroundColor: tokens.backgroundBase,
        foregroundColor: tokens.accentLime,
        title: const Text('意见反馈'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          children: [
            Text(
              '告诉我们你的想法',
              style: TextStyle(
                color: tokens.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '可以反馈问题、建议，或者你希望新增的功能。',
              style: TextStyle(
                color: tokens.textMuted,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              maxLength: 500,
              maxLines: 8,
              minLines: 8,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: tokens.textPrimary),
              decoration: InputDecoration(
                hintText: '请输入你的意见或建议',
                hintStyle: TextStyle(color: tokens.textFaint),
                filled: true,
                fillColor: tokens.panelSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: tokens.softBorder,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: tokens.softBorder,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: tokens.accentLime,
                    width: 1.4,
                  ),
                ),
              ),
            ),
            if (_submitted) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.accentLime.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: tokens.accentLime.withValues(alpha: 0.24),
                  ),
                ),
                child: Text(
                  '反馈已提交，感谢你的建议',
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: canSubmit ? _submit : null,
                style: FilledButton.styleFrom(
                  backgroundColor: tokens.accentLime,
                  foregroundColor: const Color(0xFF110B1F),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(_isSubmitting ? '提交中...' : '提交反馈'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final content = _controller.text.trim();
    if (content.isEmpty) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });
    try {
      final session = ref.read(profileSessionProvider);
      final accountId = ref.read(authNotifierProvider).accountInfo?.accountId ?? 'local-user';
      final profileId = session.activeProfile?.profileId ?? '';
      final localFeedback = LocalFeedbackService(
        db: ref.read(localDatabaseProvider),
        accountId: accountId,
        profileId: profileId,
      ).submitFeedback;
      final submitter = widget.submitFeedback ?? localFeedback;
      await submitter(content);
      if (!mounted) {
        return;
      }
      _controller.clear();
      setState(() {
        _isSubmitting = false;
        _submitted = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('反馈已提交，感谢你的建议')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('提交失败：$error')),
      );
    }
  }
}
