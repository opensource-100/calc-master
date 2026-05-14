import 'package:calc_master/app/theme_tokens.dart';
import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const appName = '家庭口算';
  static const version = '1.0.5+5';
  static const companyName = '深圳市心词源计算机技术服务有限责任公司';

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Scaffold(
      backgroundColor: tokens.backgroundDeep,
      appBar: AppBar(
        backgroundColor: tokens.backgroundBase,
        foregroundColor: tokens.accentLime,
        title: const Text('关于我们'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    Container(
                      width: 108,
                      height: 108,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: tokens.panelSurfaceHigh,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [tokens.cardShadow],
                      ),
                      child: Image.asset(
                        'logo-resources/logo-preview.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      appName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: tokens.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '家庭口算练习与成长记录工具',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: tokens.textMuted,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _InfoPanel(
                      rows: const [
                        _InfoRowData(label: '软件名称', value: appName),
                        _InfoRowData(label: '版本号', value: version),
                        _InfoRowData(
                          label: '开发主体',
                          value: companyName,
                        ),
                        _InfoRowData(
                          label: '应用说明',
                          value: '应用由$companyName开发',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  const _InfoPanel({
    required this.rows,
  });

  final List<_InfoRowData> rows;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: tokens.readableTintSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tokens.softBorder.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: [
          for (int index = 0; index < rows.length; index++) ...[
            _InfoRow(data: rows[index]),
            if (index != rows.length - 1)
              Divider(
                height: 24,
                color: tokens.softBorder.withValues(alpha: 0.3),
              ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.data,
  });

  final _InfoRowData data;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            data.label,
            style: TextStyle(
              color: tokens.textFaint,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            data.value,
            style: TextStyle(
              color: tokens.textPrimary,
              fontSize: 13,
              height: 1.45,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRowData {
  const _InfoRowData({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}
