import 'dart:ui';

import 'package:flutter/material.dart';

const calcMasterThemeTokensDefault = CalcMasterThemeTokens(
  heroBackground: Color(0xFF1F1633),
  softSurface: Color(0xCC221C31),
  softBorder: Color(0xFF362D59),
  growthChipBackground: Color(0xFF2D273C),
  readableTintSurface: Color(0xFF1E182D),
  statusHighlightBackground: Color(0x26FFB287),
  shadowColor: Color(0xE6160F24),
  backgroundBase: Color(0xFF161024),
  backgroundDeep: Color(0xFF150F23),
  panelSurface: Color(0xCC1E182D),
  panelSurfaceHigh: Color(0xFF2D273C),
  panelSurfaceHighest: Color(0xFF383147),
  textPrimary: Color(0xFFFFFFFF),
  textSecondary: Color(0xFFE5E7EB),
  textMuted: Color(0xFFC4C9B0),
  textFaint: Color(0xFF8E937D),
  accentPurple: Color(0xFF6A5FC1),
  accentMutedPurple: Color(0xFF79628C),
  accentViolet: Color(0xFF422082),
  accentLime: Color(0xFFC2EF4E),
  accentCoral: Color(0xFFFFB287),
  accentPink: Color(0xFFFA7FAA),
  glassWhite: Color(0x2EFFFFFF),
  glassDark: Color(0x2436166B),
  inputFill: Color(0xFFFFFFFF),
  inputBorder: Color(0xFFCFCFDB),
  radiusInput: 6,
  radiusStandard: 8,
  radiusComfortable: 12,
  radiusButton: 13,
  blurStrong: 18,
  surfaceShadow: BoxShadow(
    color: Color(0x14000000),
    blurRadius: 8,
    offset: Offset(0, 2),
  ),
  cardShadow: BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 15,
    offset: Offset(0, 10),
    spreadRadius: -3,
  ),
  hoverShadow: BoxShadow(
    color: Color(0x2E000000),
    blurRadius: 24,
    offset: Offset(0, 8),
  ),
  ambientGlow: BoxShadow(
    color: Color(0xE6160F24),
    blurRadius: 4,
    spreadRadius: 9,
    offset: Offset(0, 4),
  ),
  buttonInsetShadowColor: Color(0x1A000000),
);

@immutable
class CalcMasterThemeTokens extends ThemeExtension<CalcMasterThemeTokens> {
  static const fallback = calcMasterThemeTokensDefault;

  const CalcMasterThemeTokens({
    required this.heroBackground,
    required this.softSurface,
    required this.softBorder,
    required this.growthChipBackground,
    required this.readableTintSurface,
    required this.statusHighlightBackground,
    required this.shadowColor,
    required this.backgroundBase,
    required this.backgroundDeep,
    required this.panelSurface,
    required this.panelSurfaceHigh,
    required this.panelSurfaceHighest,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textFaint,
    required this.accentPurple,
    required this.accentMutedPurple,
    required this.accentViolet,
    required this.accentLime,
    required this.accentCoral,
    required this.accentPink,
    required this.glassWhite,
    required this.glassDark,
    required this.inputFill,
    required this.inputBorder,
    required this.radiusInput,
    required this.radiusStandard,
    required this.radiusComfortable,
    required this.radiusButton,
    required this.blurStrong,
    required this.surfaceShadow,
    required this.cardShadow,
    required this.hoverShadow,
    required this.ambientGlow,
    required this.buttonInsetShadowColor,
  });

  final Color heroBackground;
  final Color softSurface;
  final Color softBorder;
  final Color growthChipBackground;
  final Color readableTintSurface;
  final Color statusHighlightBackground;
  final Color shadowColor;
  final Color backgroundBase;
  final Color backgroundDeep;
  final Color panelSurface;
  final Color panelSurfaceHigh;
  final Color panelSurfaceHighest;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textFaint;
  final Color accentPurple;
  final Color accentMutedPurple;
  final Color accentViolet;
  final Color accentLime;
  final Color accentCoral;
  final Color accentPink;
  final Color glassWhite;
  final Color glassDark;
  final Color inputFill;
  final Color inputBorder;
  final double radiusInput;
  final double radiusStandard;
  final double radiusComfortable;
  final double radiusButton;
  final double blurStrong;
  final BoxShadow surfaceShadow;
  final BoxShadow cardShadow;
  final BoxShadow hoverShadow;
  final BoxShadow ambientGlow;
  final Color buttonInsetShadowColor;

  @override
  CalcMasterThemeTokens copyWith({
    Color? heroBackground,
    Color? softSurface,
    Color? softBorder,
    Color? growthChipBackground,
    Color? readableTintSurface,
    Color? statusHighlightBackground,
    Color? shadowColor,
    Color? backgroundBase,
    Color? backgroundDeep,
    Color? panelSurface,
    Color? panelSurfaceHigh,
    Color? panelSurfaceHighest,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textFaint,
    Color? accentPurple,
    Color? accentMutedPurple,
    Color? accentViolet,
    Color? accentLime,
    Color? accentCoral,
    Color? accentPink,
    Color? glassWhite,
    Color? glassDark,
    Color? inputFill,
    Color? inputBorder,
    double? radiusInput,
    double? radiusStandard,
    double? radiusComfortable,
    double? radiusButton,
    double? blurStrong,
    BoxShadow? surfaceShadow,
    BoxShadow? cardShadow,
    BoxShadow? hoverShadow,
    BoxShadow? ambientGlow,
    Color? buttonInsetShadowColor,
  }) {
    return CalcMasterThemeTokens(
      heroBackground: heroBackground ?? this.heroBackground,
      softSurface: softSurface ?? this.softSurface,
      softBorder: softBorder ?? this.softBorder,
      growthChipBackground: growthChipBackground ?? this.growthChipBackground,
      readableTintSurface: readableTintSurface ?? this.readableTintSurface,
      statusHighlightBackground:
          statusHighlightBackground ?? this.statusHighlightBackground,
      shadowColor: shadowColor ?? this.shadowColor,
      backgroundBase: backgroundBase ?? this.backgroundBase,
      backgroundDeep: backgroundDeep ?? this.backgroundDeep,
      panelSurface: panelSurface ?? this.panelSurface,
      panelSurfaceHigh: panelSurfaceHigh ?? this.panelSurfaceHigh,
      panelSurfaceHighest: panelSurfaceHighest ?? this.panelSurfaceHighest,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textFaint: textFaint ?? this.textFaint,
      accentPurple: accentPurple ?? this.accentPurple,
      accentMutedPurple: accentMutedPurple ?? this.accentMutedPurple,
      accentViolet: accentViolet ?? this.accentViolet,
      accentLime: accentLime ?? this.accentLime,
      accentCoral: accentCoral ?? this.accentCoral,
      accentPink: accentPink ?? this.accentPink,
      glassWhite: glassWhite ?? this.glassWhite,
      glassDark: glassDark ?? this.glassDark,
      inputFill: inputFill ?? this.inputFill,
      inputBorder: inputBorder ?? this.inputBorder,
      radiusInput: radiusInput ?? this.radiusInput,
      radiusStandard: radiusStandard ?? this.radiusStandard,
      radiusComfortable: radiusComfortable ?? this.radiusComfortable,
      radiusButton: radiusButton ?? this.radiusButton,
      blurStrong: blurStrong ?? this.blurStrong,
      surfaceShadow: surfaceShadow ?? this.surfaceShadow,
      cardShadow: cardShadow ?? this.cardShadow,
      hoverShadow: hoverShadow ?? this.hoverShadow,
      ambientGlow: ambientGlow ?? this.ambientGlow,
      buttonInsetShadowColor:
          buttonInsetShadowColor ?? this.buttonInsetShadowColor,
    );
  }

  @override
  CalcMasterThemeTokens lerp(
    covariant ThemeExtension<CalcMasterThemeTokens>? other,
    double t,
  ) {
    if (other is! CalcMasterThemeTokens) {
      return this;
    }

    return CalcMasterThemeTokens(
      heroBackground: Color.lerp(heroBackground, other.heroBackground, t)!,
      softSurface: Color.lerp(softSurface, other.softSurface, t)!,
      softBorder: Color.lerp(softBorder, other.softBorder, t)!,
      growthChipBackground:
          Color.lerp(growthChipBackground, other.growthChipBackground, t)!,
      readableTintSurface:
          Color.lerp(readableTintSurface, other.readableTintSurface, t)!,
      statusHighlightBackground: Color.lerp(
        statusHighlightBackground,
        other.statusHighlightBackground,
        t,
      )!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      backgroundBase: Color.lerp(backgroundBase, other.backgroundBase, t)!,
      backgroundDeep: Color.lerp(backgroundDeep, other.backgroundDeep, t)!,
      panelSurface: Color.lerp(panelSurface, other.panelSurface, t)!,
      panelSurfaceHigh:
          Color.lerp(panelSurfaceHigh, other.panelSurfaceHigh, t)!,
      panelSurfaceHighest:
          Color.lerp(panelSurfaceHighest, other.panelSurfaceHighest, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textFaint: Color.lerp(textFaint, other.textFaint, t)!,
      accentPurple: Color.lerp(accentPurple, other.accentPurple, t)!,
      accentMutedPurple:
          Color.lerp(accentMutedPurple, other.accentMutedPurple, t)!,
      accentViolet: Color.lerp(accentViolet, other.accentViolet, t)!,
      accentLime: Color.lerp(accentLime, other.accentLime, t)!,
      accentCoral: Color.lerp(accentCoral, other.accentCoral, t)!,
      accentPink: Color.lerp(accentPink, other.accentPink, t)!,
      glassWhite: Color.lerp(glassWhite, other.glassWhite, t)!,
      glassDark: Color.lerp(glassDark, other.glassDark, t)!,
      inputFill: Color.lerp(inputFill, other.inputFill, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      radiusInput: lerpDouble(radiusInput, other.radiusInput, t)!,
      radiusStandard: lerpDouble(radiusStandard, other.radiusStandard, t)!,
      radiusComfortable:
          lerpDouble(radiusComfortable, other.radiusComfortable, t)!,
      radiusButton: lerpDouble(radiusButton, other.radiusButton, t)!,
      blurStrong: lerpDouble(blurStrong, other.blurStrong, t)!,
      surfaceShadow: BoxShadow.lerp(surfaceShadow, other.surfaceShadow, t)!,
      cardShadow: BoxShadow.lerp(cardShadow, other.cardShadow, t)!,
      hoverShadow: BoxShadow.lerp(hoverShadow, other.hoverShadow, t)!,
      ambientGlow: BoxShadow.lerp(ambientGlow, other.ambientGlow, t)!,
      buttonInsetShadowColor: Color.lerp(
        buttonInsetShadowColor,
        other.buttonInsetShadowColor,
        t,
      )!,
    );
  }
}

CalcMasterThemeTokens calcMasterTokens(BuildContext context) {
  return Theme.of(context).extension<CalcMasterThemeTokens>() ??
      CalcMasterThemeTokens.fallback;
}
