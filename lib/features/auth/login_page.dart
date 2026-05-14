import 'dart:ui';

import 'package:calc_master/app/providers.dart';
import 'package:calc_master/app/theme_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final tokens = calcMasterTokens(context);

    return Scaffold(
      backgroundColor: tokens.backgroundDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: _LoginBackground()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 980;
                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    isWide ? 32 : 24,
                    24,
                    88,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 32),
                                    child: _BrandColumn(isWide: isWide),
                                  ),
                                ),
                                const SizedBox(width: 24),
                                SizedBox(
                                  width: 400,
                                  child: _LoginPanel(authState: authState),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _BrandColumn(isWide: isWide),
                                const SizedBox(height: 32),
                                _LoginPanel(authState: authState),
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: _FooterBar(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginBackground extends StatelessWidget {
  const _LoginBackground();

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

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
      child: Stack(
        children: [
          CustomPaint(
            painter: _TechnicalGridPainter(),
            child: const SizedBox.expand(),
          ),
          Positioned(
            top: -80,
            left: -80,
            child: _GlowOrb(
              size: 320,
              color: tokens.accentPurple.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            right: 24,
            bottom: 120,
            child: _GlowOrb(
              size: 240,
              color: tokens.accentLime.withValues(alpha: 0.10),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandColumn extends StatelessWidget {
  const _BrandColumn({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final align = isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center;

    return Padding(
      padding: EdgeInsets.only(top: isWide ? 32 : 8),
      child: Column(
        crossAxisAlignment: align,
        children: [
          const _BrandBadge(),
          const SizedBox(height: 28),
          _BrandTextBlock(isWide: isWide),
        ],
      ),
    );
  }
}

class _BrandBadge extends StatelessWidget {
  const _BrandBadge();

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: const Color(0x331A1428),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: tokens.accentLime.withValues(alpha: 0.24),
        ),
        boxShadow: [
          BoxShadow(
            color: tokens.accentLime.withValues(alpha: 0.18),
            blurRadius: 24,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Image.asset(
          'logo-resources/logo-foreground.png',
          key: const Key('login-brand-logo'),
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

class _BrandTextBlock extends StatelessWidget {
  const _BrandTextBlock({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);

    return Column(
      crossAxisAlignment:
          isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          '家庭\n口算',
          textAlign: isWide ? TextAlign.start : TextAlign.center,
          style: TextStyle(
            color: tokens.accentLime,
            fontSize: isWide ? 88 : 64,
            height: 1.05,
            fontWeight: FontWeight.w700,
            letterSpacing: -2.5,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Text(
            '掌握计算艺术',
            textAlign: isWide ? TextAlign.start : TextAlign.center,
            style: TextStyle(
              color: tokens.textMuted,
              fontSize: isWide ? 28 : 22,
              height: 1.2,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment:
              isWide ? MainAxisAlignment.start : MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 1,
              color: tokens.textFaint.withValues(alpha: 0.35),
            ),
            const SizedBox(width: 16),
            Text(
              '精确 • 严谨 • 高效',
              style: _labelStyle(color: tokens.textFaint),
            ),
            if (!isWide) ...[
              const SizedBox(width: 16),
              Container(
                width: 48,
                height: 1,
                color: tokens.textFaint.withValues(alpha: 0.35),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _LoginPanel extends ConsumerStatefulWidget {
  const _LoginPanel({required this.authState});

  final AuthState authState;

  @override
  ConsumerState<_LoginPanel> createState() => _LoginPanelState();
}

class _LoginPanelState extends ConsumerState<_LoginPanel> {
  String? _localError;

  Future<void> _goProfilesIfAuthenticated(BuildContext context) async {
    if (!mounted) {
      return;
    }
    if (ref.read(authNotifierProvider).isAuthenticated) {
      context.go('/profiles');
    }
  }

  Future<void> _handleDemoLogin(BuildContext context) async {
    setState(() {
      _localError = null;
    });
    try {
      await ref.read(authNotifierProvider.notifier).loginDemo();
      if (!context.mounted) {
        return;
      }
      await _goProfilesIfAuthenticated(context);
    } catch (error, stackTrace) {
      debugPrint('LoginPage.demoLogin error: $error');
      debugPrint('LoginPage.demoLogin stack: $stackTrace');
      if (!mounted) {
        return;
      }
      setState(() {
        _localError = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    final authState = widget.authState;
    final errorMessage = _localError ?? authState.errorMessage;

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: tokens.blurStrong,
          sigmaY: tokens.blurStrong,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xD91E182D),
            border: Border.all(color: const Color(0x26444936)),
            boxShadow: const [
              BoxShadow(
                color: Color(0xCC110B1F),
                blurRadius: 40,
                offset: Offset(0, 20),
              ),
            ],
          ),
          child: Stack(
            children: [
              const Positioned(
                top: 14,
                right: 14,
                child: _PanelCornerAccent(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      '演示身份',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFFC7BFFF),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '开源版使用本地演示账号进入练习中心',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: tokens.textFaint,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _DemoAccountPreview(accountId: 'demo-parent'),
                    const SizedBox(height: 18),
                    _LoginActionButton(
                      isLoading: authState.isLoading,
                      buttonColor: tokens.accentLime,
                      foregroundColor: const Color(0xFF171421),
                      label: '模拟登录',
                      icon: Icons.login_rounded,
                      onPressed: authState.isLoading
                          ? null
                          : () => _handleDemoLogin(context),
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x33FFB4AB),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: const Color(0x55FFB4AB),
                          ),
                        ),
                        child: Text(
                          errorMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFFFFDAD6),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DemoAccountPreview extends StatelessWidget {
  const _DemoAccountPreview({required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x26171421),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: tokens.accentLime.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          Text(
            accountId,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: tokens.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '默认演示账号',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: tokens.textFaint,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginActionButton extends StatelessWidget {
  const _LoginActionButton({
    required this.isLoading,
    required this.buttonColor,
    required this.foregroundColor,
    required this.label,
    this.icon,
    required this.onPressed,
  });

  final bool isLoading;
  final Color buttonColor;
  final Color foregroundColor;
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = calcMasterTokens(context);
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(tokens.radiusStandard),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: Color(0x1AFFFFFF),
              blurRadius: 1,
              offset: Offset(0, -1),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: foregroundColor,
            minimumSize: const Size.fromHeight(54),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 20),
                      const SizedBox(width: 8),
                    ],
                    Text(label),
                  ],
                ),
        ),
      ),
    );
  }
}

class _PanelCornerAccent extends StatelessWidget {
  const _PanelCornerAccent();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        children: const [
          Positioned(
            top: 0,
            right: 0,
            child: _AccentDot(size: 8, color: Color(0xFFC2EF4E)),
          ),
          Positioned(
            top: 2,
            right: 18,
            child: _AccentDot(size: 4, color: Color(0x66444936)),
          ),
          Positioned(
            top: 18,
            right: 2,
            child: _AccentDot(size: 4, color: Color(0x66444936)),
          ),
        ],
      ),
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: color,
    );
  }
}

class _FooterBar extends StatelessWidget {
  const _FooterBar();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final packageInfo = snapshot.data;
        final buildLabel = packageInfo == null
            ? '版本 --'
            : '版本 ${packageInfo.version}+${packageInfo.buildNumber}';

        return Center(
          child: _MonoLabel(buildLabel, tracking: 3),
        );
      },
    );
  }
}

class _MonoLabel extends StatelessWidget {
  const _MonoLabel(
    this.text, {
    this.tracking = 2,
  });

  final String text;
  final double tracking;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: const Color(0xFF8E937D),
        fontSize: 9,
        height: 1.4,
        letterSpacing: tracking,
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color,
              blurRadius: 120,
              spreadRadius: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _TechnicalGridPainter extends CustomPainter {
  const _TechnicalGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x266A5FC1);
    const spacing = 40.0;
    for (double y = 2; y < size.height; y += spacing) {
      for (double x = 2; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

TextStyle _labelStyle({
  required Color color,
  FontWeight fontWeight = FontWeight.w500,
}) {
  return TextStyle(
    color: color,
    fontSize: 10,
    height: 1.4,
    fontWeight: fontWeight,
    letterSpacing: 2,
  );
}
