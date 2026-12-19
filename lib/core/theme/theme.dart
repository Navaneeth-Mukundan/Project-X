import 'package:flutter/material.dart';
import 'colors.dart';
import 'typography.dart';

ThemeData buildTheme() {
  final scheme = const ColorScheme.dark(
    surface: XColors.surface,
    primary: XColors.accentBlue,
    secondary: XColors.accentPurple,
    error: XColors.bad,
    onSurface: XColors.text,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: XColors.bg,
    canvasColor: XColors.bg,
    fontFamily: 'Inter',
    splashFactory: NoSplash.splashFactory,
    dividerColor: XColors.border,
    textTheme: const TextTheme(
      bodyLarge: XText.bodyL,
      bodyMedium: XText.body,
      bodySmall: XText.caption,
      labelMedium: XText.label,
      headlineMedium: XText.h2,
      headlineLarge: XText.h1,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: XColors.surface,
      modalBackgroundColor: XColors.surface,
    ),
  );
}
