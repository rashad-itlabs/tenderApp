import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/misc.dart';
import '../../domain/entities/tender_filter.dart';
import '../tender_labels.dart';

Future<TenderSort?> showSortSheet(BuildContext context, TenderSort current) {
  return showModalBottomSheet<TenderSort>(
    context: context,
    useRootNavigator: true,
    builder: (context) {
      final l10n = context.l10n;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 10, AppSpacing.page, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: SheetHandle()),
              const SizedBox(height: 16),
              Text(l10n.sortTitle, style: context.text.headlineSmall),
              const SizedBox(height: 8),
              for (final s in TenderSort.values)
                InkWell(
                  borderRadius: AppRadius.tileAll,
                  onTap: () => Navigator.of(context).pop(s),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.label(l10n),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: s == current ? FontWeight.w800 : FontWeight.w600,
                              color: context.palette.textPrimary,
                            ),
                          ),
                        ),
                        AppRadio(selected: s == current),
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
