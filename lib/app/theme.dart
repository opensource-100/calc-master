import 'package:calc_master/app/theme_tokens.dart';
import 'package:flutter/material.dart';

ThemeData buildCalcMasterTheme() {
  const tokens = calcMasterThemeTokensDefault;
  final colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: tokens.accentPurple,
    onPrimary: Colors.white,
    secondary: tokens.accentMutedPurple,
    onSecondary: Colors.white,
    tertiary: tokens.accentLime,
    onTertiary: Color(0xFF151F00),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    surface: tokens.backgroundBase,
    onSurface: tokens.textPrimary,
    onSurfaceVariant: tokens.textMuted,
    outline: tokens.softBorder,
    outlineVariant: Color(0xFF584674),
    shadow: Color(0xE6160F24),
    scrim: Color(0x80150F23),
    inverseSurface: Color(0xFFE9DEFA),
    onInverseSurface: Color(0xFF342D43),
    inversePrimary: Color(0xFFC7BFFF),
    surfaceTint: tokens.accentPurple,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
  ).textTheme;

  TextStyle uiStyle(
    double size,
    FontWeight weight, {
    Color? color,
    double height = 1.4,
    double? letterSpacing,
    bool uppercase = false,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color ?? colorScheme.onSurface,
      letterSpacing: letterSpacing,
      textBaseline: TextBaseline.alphabetic,
    );
  }

  final textTheme = base.copyWith(
    displayLarge: uiStyle(
      88,
      FontWeight.w700,
      color: tokens.accentLime,
      height: 1.1,
    ),
    displayMedium: uiStyle(
      60,
      FontWeight.w500,
      color: colorScheme.onSurface,
      height: 1.1,
    ),
    headlineLarge: uiStyle(30, FontWeight.w400, height: 1.2),
    headlineMedium: uiStyle(27, FontWeight.w500, height: 1.25),
    headlineSmall: uiStyle(24, FontWeight.w500, height: 1.25),
    titleLarge: uiStyle(20, FontWeight.w600, height: 1.25),
    titleMedium: uiStyle(16, FontWeight.w600, height: 1.5),
    titleSmall: uiStyle(15, FontWeight.w500, height: 1.4),
    bodyLarge: uiStyle(16, FontWeight.w400, color: tokens.textSecondary),
    bodyMedium: uiStyle(16, FontWeight.w500, color: tokens.textSecondary),
    bodySmall: uiStyle(14, FontWeight.w500, color: tokens.textMuted),
    labelLarge: uiStyle(
      14,
      FontWeight.w700,
      color: colorScheme.onPrimary,
      height: 1.2,
      letterSpacing: 0.2,
    ),
    labelMedium: uiStyle(
      12,
      FontWeight.w600,
      color: tokens.textMuted,
      height: 1.5,
      letterSpacing: 0.2,
    ),
    labelSmall: uiStyle(
      10,
      FontWeight.w600,
      color: tokens.textFaint,
      height: 1.8,
      letterSpacing: 0.25,
    ),
  );

  final buttonLabel = uiStyle(
    14,
    FontWeight.w700,
    color: Colors.white,
    height: 1.2,
    letterSpacing: 0.2,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: tokens.backgroundBase,
    canvasColor: tokens.backgroundBase,
    splashFactory: InkRipple.splashFactory,
    textTheme: textTheme,
    dividerColor: tokens.softBorder,
    cardTheme: CardThemeData(
      color: tokens.softSurface,
      elevation: 0,
      shadowColor: tokens.shadowColor,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusComfortable),
        side: BorderSide(color: tokens.softBorder),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: tokens.accentMutedPurple,
        foregroundColor: Colors.white,
        disabledBackgroundColor: tokens.panelSurfaceHigh,
        disabledForegroundColor: tokens.textFaint,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: buttonLabel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusButton),
          side: const BorderSide(color: Color(0xFF584674)),
        ),
        elevation: 0,
        shadowColor: Colors.transparent,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.onSurface,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        textStyle: buttonLabel,
        backgroundColor: tokens.glassWhite,
        side: BorderSide(color: tokens.softBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusComfortable),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: tokens.accentPurple,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        textStyle: uiStyle(
          14,
          FontWeight.w700,
          color: tokens.accentPurple,
          height: 1.2,
          letterSpacing: 0.2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusStandard),
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.all(10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusStandard),
        ),
        foregroundColor: colorScheme.onSurface,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: tokens.inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      hintStyle: uiStyle(
        16,
        FontWeight.w400,
        color: const Color(0xFF6B7280),
        height: 1.5,
      ),
      labelStyle: uiStyle(
        16,
        FontWeight.w500,
        color: const Color(0xFF4B5563),
        height: 1.5,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusInput),
        borderSide: BorderSide(color: tokens.inputBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusInput),
        borderSide: BorderSide(color: tokens.inputBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusInput),
        borderSide: BorderSide(color: tokens.inputBorder),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusInput),
        borderSide: const BorderSide(color: Color(0xFFFFB4AB)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusInput),
        borderSide: const BorderSide(color: Color(0xFFFFB4AB)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: tokens.panelSurface,
      indicatorColor: tokens.accentViolet,
      labelTextStyle: WidgetStatePropertyAll(
        uiStyle(12, FontWeight.w600, color: tokens.textSecondary),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: tokens.accentMutedPurple,
      contentTextStyle: uiStyle(
        14,
        FontWeight.w500,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusStandard),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    extensions: const [tokens],
  );
}
