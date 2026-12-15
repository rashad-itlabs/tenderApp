import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/app_palette.dart';

enum SnackTone { info, success, error }

extension ContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;

  TextTheme get text => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Azərbaycan/türk dilləri üçün düzgün böyük hərf: i → İ.
  String upper(String value) {
    final lang = Localizations.localeOf(this).languageCode;
    if (lang == 'az' || lang == 'tr') return value.replaceAll('i', 'İ').toUpperCase();
    return value.toUpperCase();
  }

  void showSnack(String message, {SnackTone tone = SnackTone.info}) {
    final p = palette;
    final (icon, color) = switch (tone) {
      SnackTone.info => (Icons.info_rounded, p.primaryStrong),
      SnackTone.success => (Icons.check_circle_rounded, p.success),
      SnackTone.error => (Icons.error_rounded, p.danger),
    };
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: tone == SnackTone.info ? Colors.white : color, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }
}
