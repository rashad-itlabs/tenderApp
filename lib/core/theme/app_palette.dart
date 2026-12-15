import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Dizayn tokenləri (Variant B · Qradiyent). Light və Dark üçün ayrıca dəst.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.inputFill,
    required this.border,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primaryStrong,
    required this.primarySoft,
    required this.primarySoftBorder,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.headerGradient,
    required this.primaryGradient,
    required this.accentGradient,
    required this.cardShadow,
    required this.cardBorder,
    required this.navBackground,
    required this.navShadow,
    required this.primaryShadow,
  });

  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color inputFill;
  final Color border;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primaryStrong;
  final Color primarySoft;
  final Color primarySoftBorder;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final LinearGradient headerGradient;
  final LinearGradient primaryGradient;

  /// "Ən çox seçilən" lenti kimi vurğular üçün.
  final LinearGradient accentGradient;
  final List<BoxShadow> cardShadow;

  /// Dark rejimdə kartlar kölgə əvəzinə nazik haşiyə ilə ayrılır.
  final Color? cardBorder;
  final Color navBackground;
  final List<BoxShadow> navShadow;
  final List<BoxShadow> primaryShadow;

  // Qradiyent başlıq üzərindəki elementlər (hər iki rejimdə eyni).
  static const onHeader = AppColors.white;
  static const onHeaderMuted = Color(0xD1FFFFFF);
  static const onHeaderFaint = Color(0xA8FFFFFF);
  static const glass = Color(0x21FFFFFF);
  static const glassBorder = Color(0x33FFFFFF);

  static const light = AppPalette(
    background: Color(0xFFF3F6FC),
    surface: AppColors.white,
    surfaceMuted: Color(0xFFEEF2FA),
    inputFill: Color(0xFFF3F6FC),
    border: Color(0xFFE1E8F4),
    divider: Color(0xFFEEF2F9),
    textPrimary: AppColors.navy,
    textSecondary: Color(0xFF4A5878),
    textMuted: Color(0xFF8E9AB3),
    primary: AppColors.blue600,
    primaryStrong: AppColors.blue700,
    primarySoft: AppColors.blue100,
    primarySoftBorder: Color(0xFFC9D8FF),
    success: AppColors.emerald600,
    successSoft: Color(0xFFE3F7EE),
    warning: AppColors.amber600,
    warningSoft: Color(0xFFFFF3DC),
    danger: AppColors.rose600,
    dangerSoft: Color(0xFFFFE8EE),
    headerGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.blue900, AppColors.blue700, AppColors.blue500],
      stops: [0, .52, 1],
    ),
    primaryGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.blue700, AppColors.blue500],
    ),
    accentGradient: LinearGradient(colors: [AppColors.amber500, AppColors.amber400]),
    cardShadow: [
      BoxShadow(color: Color(0x381E3A8A), blurRadius: 30, offset: Offset(0, 10), spreadRadius: -14),
    ],
    cardBorder: null,
    navBackground: AppColors.white,
    navShadow: [
      BoxShadow(color: Color(0x5C0F235F), blurRadius: 40, offset: Offset(0, 18), spreadRadius: -12),
      BoxShadow(color: Color(0x0D1E3A8A), blurRadius: 0, spreadRadius: 1),
    ],
    primaryShadow: [
      BoxShadow(color: Color(0x992563EB), blurRadius: 24, offset: Offset(0, 12), spreadRadius: -10),
    ],
  );

  static const dark = AppPalette(
    background: AppColors.ink,
    surface: Color(0xFF111A2E),
    surfaceMuted: Color(0xFF18233B),
    inputFill: Color(0xFF0D1629),
    border: Color(0xFF1F2B45),
    divider: Color(0xFF18233A),
    textPrimary: Color(0xFFEEF2F9),
    textSecondary: Color(0xFF9AA8C3),
    textMuted: Color(0xFF6B7A99),
    primary: AppColors.blue500,
    primaryStrong: AppColors.blue400,
    primarySoft: Color(0x243B82F6),
    primarySoftBorder: Color(0x5260A5FA),
    success: AppColors.emerald400,
    successSoft: Color(0x1F34D399),
    warning: AppColors.amber400,
    warningSoft: Color(0x1FFBBF24),
    danger: AppColors.rose400,
    dangerSoft: Color(0x21FB7185),
    headerGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.blue950, Color(0xFF1A3BA0), AppColors.blue600],
      stops: [0, .55, 1],
    ),
    primaryGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.blue600, AppColors.blue500],
    ),
    accentGradient: LinearGradient(colors: [AppColors.amber500, AppColors.amber400]),
    cardShadow: [],
    cardBorder: Color(0xFF1F2B45),
    navBackground: Color(0xFF131D33),
    navShadow: [
      BoxShadow(color: Color(0xCC000000), blurRadius: 40, offset: Offset(0, 18), spreadRadius: -12),
      BoxShadow(color: Color(0x1A93C5FD), blurRadius: 0, spreadRadius: 1),
    ],
    primaryShadow: [
      BoxShadow(color: Color(0x993B82F6), blurRadius: 28, offset: Offset(0, 10), spreadRadius: -8),
    ],
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? inputFill,
    Color? border,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primaryStrong,
    Color? primarySoft,
    Color? primarySoftBorder,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
    LinearGradient? headerGradient,
    LinearGradient? primaryGradient,
    LinearGradient? accentGradient,
    List<BoxShadow>? cardShadow,
    Color? cardBorder,
    Color? navBackground,
    List<BoxShadow>? navShadow,
    List<BoxShadow>? primaryShadow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      inputFill: inputFill ?? this.inputFill,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      primaryStrong: primaryStrong ?? this.primaryStrong,
      primarySoft: primarySoft ?? this.primarySoft,
      primarySoftBorder: primarySoftBorder ?? this.primarySoftBorder,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      danger: danger ?? this.danger,
      dangerSoft: dangerSoft ?? this.dangerSoft,
      headerGradient: headerGradient ?? this.headerGradient,
      primaryGradient: primaryGradient ?? this.primaryGradient,
      accentGradient: accentGradient ?? this.accentGradient,
      cardShadow: cardShadow ?? this.cardShadow,
      cardBorder: cardBorder ?? this.cardBorder,
      navBackground: navBackground ?? this.navBackground,
      navShadow: navShadow ?? this.navShadow,
      primaryShadow: primaryShadow ?? this.primaryShadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceMuted: c(surfaceMuted, other.surfaceMuted),
      inputFill: c(inputFill, other.inputFill),
      border: c(border, other.border),
      divider: c(divider, other.divider),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textMuted: c(textMuted, other.textMuted),
      primary: c(primary, other.primary),
      primaryStrong: c(primaryStrong, other.primaryStrong),
      primarySoft: c(primarySoft, other.primarySoft),
      primarySoftBorder: c(primarySoftBorder, other.primarySoftBorder),
      success: c(success, other.success),
      successSoft: c(successSoft, other.successSoft),
      warning: c(warning, other.warning),
      warningSoft: c(warningSoft, other.warningSoft),
      danger: c(danger, other.danger),
      dangerSoft: c(dangerSoft, other.dangerSoft),
      headerGradient: LinearGradient.lerp(headerGradient, other.headerGradient, t)!,
      primaryGradient: LinearGradient.lerp(primaryGradient, other.primaryGradient, t)!,
      accentGradient: LinearGradient.lerp(accentGradient, other.accentGradient, t)!,
      cardShadow: BoxShadow.lerpList(cardShadow, other.cardShadow, t) ?? const [],
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t),
      navBackground: c(navBackground, other.navBackground),
      navShadow: BoxShadow.lerpList(navShadow, other.navShadow, t) ?? const [],
      primaryShadow: BoxShadow.lerpList(primaryShadow, other.primaryShadow, t) ?? const [],
    );
  }
}
