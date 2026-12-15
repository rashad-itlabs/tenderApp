import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_palette.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(AppPalette.light, Brightness.light);

  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: AppColors.white,
      primaryContainer: p.primarySoft,
      onPrimaryContainer: p.primaryStrong,
      secondary: p.success,
      onSecondary: AppColors.white,
      error: p.danger,
      onError: AppColors.white,
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      outline: p.border,
      outlineVariant: p.divider,
      surfaceContainerHighest: p.surfaceMuted,
    );

    final text = _textTheme(p);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      fontFamily: AppFonts.primary,
      fontFamilyFallback: const [AppFonts.fallback],
      textTheme: text,
      extensions: [p],
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(color: p.divider, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: p.textPrimary, size: 22),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.primary.withValues(alpha: .25),
        selectionHandleColor: p.primary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.primary),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.light ? AppColors.navy : p.surfaceMuted,
        contentTextStyle: text.bodyMedium?.copyWith(color: AppColors.white, fontWeight: FontWeight.w600),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.inputAll),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: p.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.cardAll),
        titleTextStyle: text.titleMedium,
        contentTextStyle: text.bodyMedium,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.primary,
          textStyle: text.labelLarge,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(AppPalette p) {
    // Şrift birbaşa stilə yazılır: komponent temaları (TextButton, SnackBar, Dialog)
    // bu stilləri ThemeData-nın fontFamily-si tətbiq olunmadan istifadə edir.
    TextStyle s(double size, FontWeight w, {double? height, double ls = 0, Color? color}) => TextStyle(
          fontFamily: AppFonts.primary,
          fontFamilyFallback: const [AppFonts.fallback],
          fontSize: size,
          fontWeight: w,
          height: height,
          letterSpacing: ls,
          color: color ?? p.textPrimary,
        );

    return TextTheme(
      displaySmall: s(27, FontWeight.w800, height: 1.18, ls: -.6),
      headlineMedium: s(24, FontWeight.w800, height: 1.2, ls: -.5),
      headlineSmall: s(21, FontWeight.w800, height: 1.25, ls: -.4),
      titleLarge: s(19, FontWeight.w800, height: 1.25, ls: -.3),
      titleMedium: s(16, FontWeight.w800, height: 1.3, ls: -.15),
      titleSmall: s(15, FontWeight.w700, height: 1.38),
      bodyLarge: s(15, FontWeight.w500, height: 1.5),
      bodyMedium: s(14, FontWeight.w500, height: 1.5, color: p.textSecondary),
      bodySmall: s(12.5, FontWeight.w500, height: 1.4, color: p.textMuted),
      labelLarge: s(15, FontWeight.w700),
      labelMedium: s(13, FontWeight.w700),
      labelSmall: s(11, FontWeight.w800, ls: .6, color: p.textSecondary),
    );
  }
}
