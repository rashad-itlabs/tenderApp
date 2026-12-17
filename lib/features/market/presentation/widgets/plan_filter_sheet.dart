import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/filter_section.dart';
import '../../../intel/presentation/widgets/filter_sheet_frame.dart';
import '../../domain/entities/purchase_plan.dart';
import '../market_labels.dart';
import 'category_choice.dart';

Future<PlanFilter?> showPlanFilterSheet(BuildContext context, PlanFilter current, {required bool hasMine}) =>
    showFilterSheet(context, _PlanFilterSheet(current: current, hasMine: hasMine));

/// Üsul şərti: hamısı, hamıya açıq olanlar və ya biri.
typedef _MethodChoice = ({bool openToAll, PlanMethod? method});

class _PlanFilterSheet extends StatefulWidget {
  const _PlanFilterSheet({required this.current, required this.hasMine});

  final PlanFilter current;
  final bool hasMine;

  @override
  State<_PlanFilterSheet> createState() => _PlanFilterSheetState();
}

class _PlanFilterSheetState extends State<_PlanFilterSheet> {
  late final _buyer = TextEditingController(text: widget.current.buyer);
  late PlanFilter _draft = widget.current;

  @override
  void dispose() {
    _buyer.dispose();
    super.dispose();
  }

  void _clear() {
    _buyer.clear();
    setState(() {
      _draft = _draft.copyWith(
        sort: PlanSort.month,
        category: () => null,
        mine: false,
        openToAll: false,
        method: () => null,
        addedDays: () => null,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FilterSheetFrame(
      onClear: _clear,
      onApply: () => Navigator.of(context).pop(_draft.copyWith(buyer: _buyer.text.trim())),
      children: [
        FilterSection(
          title: l10n.sortTitle,
          child: ChoiceChips(
            values: PlanSort.values,
            selected: _draft.sort,
            label: (v) => v.label(l10n),
            onSelected: (v) => setState(() => _draft = _draft.copyWith(sort: v)),
          ),
        ),
        CategoryChoiceSection(
          value: (mine: _draft.mine, code: _draft.category),
          hasMine: widget.hasMine,
          onChanged: (v) => setState(() => _draft = _draft.copyWith(mine: v.mine, category: () => v.code)),
        ),
        FilterSection(
          title: l10n.filterType,
          child: ChoiceChips<_MethodChoice>(
            values: [
              (openToAll: false, method: null),
              (openToAll: true, method: null),
              for (final method in PlanMethod.values) (openToAll: false, method: method),
            ],
            selected: (openToAll: _draft.openToAll, method: _draft.method),
            label: (v) => v.openToAll ? l10n.planMethodOpenToAll : v.method?.label(l10n) ?? l10n.commonAll,
            onSelected: (v) =>
                setState(() => _draft = _draft.copyWith(openToAll: v.openToAll, method: () => v.method)),
          ),
        ),
        FilterSection(
          title: l10n.planAddedTitle,
          child: ChoiceChips<int?>(
            values: const [null, 1, 7],
            selected: _draft.addedDays,
            label: (v) => switch (v) { null => l10n.planAddedAny, 1 => l10n.periodToday, _ => l10n.periodLast7 },
            onSelected: (v) => setState(() => _draft = _draft.copyWith(addedDays: () => v)),
          ),
        ),
        const SizedBox(height: 18),
        AppTextField(label: l10n.buyerLabel, controller: _buyer),
      ],
    );
  }
}
