import 'package:flutter/material.dart';

/// Brendin xam rəngləri. Ekranlarda birbaşa yox, [AppPalette] vasitəsilə istifadə olunur.
abstract final class AppColors {
  static const blue950 = Color(0xFF0F1F57);
  static const blue900 = Color(0xFF172F7A);
  static const blue800 = Color(0xFF1E3A8A);
  static const blue700 = Color(0xFF1D4ED8);
  static const blue600 = Color(0xFF2563EB);
  static const blue500 = Color(0xFF3B82F6);
  static const blue400 = Color(0xFF60A5FA);
  static const blue300 = Color(0xFF93C5FD);
  static const blue100 = Color(0xFFE8EFFF);

  static const navy = Color(0xFF0B1736);
  static const ink = Color(0xFF0A0F1E);

  static const emerald600 = Color(0xFF059669);
  static const emerald500 = Color(0xFF10B981);
  static const emerald400 = Color(0xFF34D399);
  static const emerald300 = Color(0xFF6EE7B7);

  static const amber600 = Color(0xFFC2680A);
  static const amber500 = Color(0xFFF59E0B);
  static const amber400 = Color(0xFFFBBF24);
  static const amber300 = Color(0xFFFCD34D);

  static const rose600 = Color(0xFFE11D48);
  static const rose400 = Color(0xFFFB7185);
  static const red500 = Color(0xFFEF4444);

  static const white = Color(0xFFFFFFFF);
}

abstract final class AppFonts {
  static const primary = 'PlusJakartaSans';

  /// Kirill hərfləri üçün.
  static const fallback = 'Manrope';
}
