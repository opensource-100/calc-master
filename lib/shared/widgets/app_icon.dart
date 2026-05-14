import 'package:flutter/material.dart';

class AppIcon extends StatelessWidget {
  const AppIcon.home(
    this.name, {
    super.key,
    this.size = 28,
  });

  final String name;
  final double size;

  String get _assetPath => 'assets/icons/home/$name.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}
