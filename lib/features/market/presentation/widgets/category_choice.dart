import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/filter_section.dart';
import '../../../intel/presentation/widgets/filter_sheet_frame.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../../tenders/presentation/tender_labels.dart';

/// Kateqoriya şərti: hamısı, profildəkilər ([mine]) və ya biri.
typedef CategoryChoice = ({bool mine, CategoryCode? code});

class CategoryChoiceSection extends StatelessWidget {
  const CategoryChoiceSection({super.key, required this.value, required this.hasMine, required this.onChanged});

  final CategoryChoice value;

  /// Profildə kateqoriya seçilib.
  final bool hasMine;
  final ValueChanged<CategoryChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FilterSection(
      title: l10n.filterCategory,
      child: ChoiceChips<CategoryChoice>(
        values: [
          (mine: false, code: null),
          if (hasMine) (mine: true, code: null),
          for (final code in CategoryCode.values) (mine: false, code: code),
        ],
        selected: value,
        label: (v) => v.mine ? l10n.filterMine : v.code?.label(l10n) ?? l10n.commonAll,
        onSelected: onChanged,
      ),
    );
  }
}
