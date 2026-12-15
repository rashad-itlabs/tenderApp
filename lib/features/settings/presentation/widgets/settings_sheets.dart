import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/misc.dart';
import '../../domain/repositories/settings_repository.dart';
import '../bloc/settings_bloc.dart';

extension AppThemePreferenceUi on AppThemePreference {
  String label(AppLocalizations l10n) => switch (this) {
        AppThemePreference.system => l10n.themeSystem,
        AppThemePreference.light => l10n.themeLight,
        AppThemePreference.dark => l10n.themeDark,
      };

  IconData get icon => switch (this) {
        AppThemePreference.system => Icons.brightness_auto_rounded,
        AppThemePreference.light => Icons.light_mode_rounded,
        AppThemePreference.dark => Icons.dark_mode_rounded,
      };
}

Future<void> showLanguageSheet(BuildContext context) {
  final bloc = context.read<SettingsBloc>();
  final current = Localizations.localeOf(context).languageCode;
  return _showOptions(
    context,
    title: context.l10n.languageTitle,
    options: [
      for (final code in SupportedLanguages.codes)
        _Option(
          label: SupportedLanguages.nativeNames[code]!,
          leading: Text(code.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800)),
          selected: code == current,
          onTap: () => bloc.add(SettingsLanguageChanged(code)),
        ),
    ],
  );
}

Future<void> showThemeSheet(BuildContext context) {
  final bloc = context.read<SettingsBloc>();
  final current = bloc.state.theme;
  final l10n = context.l10n;
  return _showOptions(
    context,
    title: l10n.themeTitle,
    options: [
      for (final t in AppThemePreference.values)
        _Option(
          label: t.label(l10n),
          leading: Icon(t.icon),
          selected: t == current,
          onTap: () => bloc.add(SettingsThemeChanged(t)),
        ),
    ],
  );
}

class _Option {
  const _Option({required this.label, required this.leading, required this.selected, required this.onTap});

  final String label;
  final Widget leading;
  final bool selected;
  final VoidCallback onTap;
}

Future<void> _showOptions(BuildContext context, {required String title, required List<_Option> options}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    builder: (sheetContext) {
      final p = sheetContext.palette;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 10, AppSpacing.page, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: SheetHandle()),
              const SizedBox(height: 16),
              Text(title, style: sheetContext.text.headlineSmall),
              const SizedBox(height: 10),
              for (final o in options)
                InkWell(
                  borderRadius: AppRadius.tileAll,
                  onTap: () {
                    o.onTap();
                    Navigator.of(sheetContext).pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: o.selected ? p.primarySoft : p.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconTheme.merge(
                            data: IconThemeData(color: o.selected ? p.primary : p.textSecondary, size: 21),
                            child: DefaultTextStyle.merge(
                              style: TextStyle(fontSize: 13, color: o.selected ? p.primary : p.textSecondary),
                              child: o.leading,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            o.label,
                            style: TextStyle(fontSize: 15.5, fontWeight: o.selected ? FontWeight.w800 : FontWeight.w600, color: p.textPrimary),
                          ),
                        ),
                        AppRadio(selected: o.selected),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
