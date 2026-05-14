import 'package:flutter/material.dart';

class ProfileAvatarArt extends StatelessWidget {
  const ProfileAvatarArt({
    super.key,
    required this.avatarIndex,
    required this.size,
    this.isSelected = false,
    this.showBadge = false,
  });

  final int avatarIndex;
  final double size;
  final bool isSelected;
  final bool showBadge;

  static const int avatarCount = 16;

  @override
  Widget build(BuildContext context) {
    final normalizedIndex = avatarIndex % avatarCount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: size,
          height: size,
          padding: EdgeInsets.all(size * 0.06),
          decoration: BoxDecoration(
            color: const Color(0xFF2D273C),
            borderRadius: BorderRadius.circular(size * 0.14),
            border: Border.all(
              color: isSelected ? const Color(0xFFC2EF4E) : Colors.transparent,
              width: 2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0x33C2EF4E),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(size * 0.12),
              image: DecorationImage(
                image: AssetImage(_assetPath(normalizedIndex)),
                fit: BoxFit.cover,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.12),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.04),
                    Colors.black.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (showBadge)
          Positioned(
            right: -size * 0.04,
            bottom: -size * 0.04,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: const Color(0xFFC2EF4E),
                borderRadius: BorderRadius.circular(size * 0.06),
              ),
              child: Icon(
                Icons.verified_rounded,
                size: size * 0.18,
                color: const Color(0xFF273500),
              ),
            ),
          ),
      ],
    );
  }

  String _assetPath(int index) => 'assets/avatars/avatar_${index + 1}.png';
}
