import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/filter_section.dart';
import '../../../../core/widgets/misc.dart';

Future<F?> showFilterSheet<F>(BuildContext context, Widget sheet) => showModalBottomSheet<F>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => sheet,
    );

/// Filtr pəncərəsinin çərçivəsi: başlıq, sürüşən məzmun və altda düymə.
class FilterSheetFrame extends StatelessWidget {
  const FilterSheetFrame({super.key, this.title, required this.children, required this.onClear, required this.onApply});

  /// Verilməyibsə, "Filtrlər".
  final String? title;
  final List<Widget> children;
  final VoidCallback onClear;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, 0),
              child: Row(
                children: [
                  Expanded(child: Text(title ?? l10n.filtersTitle, style: context.text.headlineSmall)),
                  AppLink(label: l10n.commonClear, fontSize: 14, onTap: onClear),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, AppSpacing.page, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: AppButton(label: l10n.applyFilters, onPressed: onApply),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bir seçimli chip-lər.
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({super.key, required this.values, required this.selected, required this.label, required this.onSelected});

  final List<T> values;
  final T selected;
  final String Function(T value) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => ChipWrap(
        children: [
          for (final v in values)
            AppChip(label: label(v), style: AppChipStyle.soft, selected: v == selected, onTap: () => onSelected(v)),
        ],
      );
}
