import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/filter_section.dart';
import '../../../intel/presentation/widgets/filter_sheet_frame.dart';
import '../../domain/entities/contract.dart';
import '../market_labels.dart';
import 'category_choice.dart';

Future<ContractFilter?> showContractFilterSheet(BuildContext context, ContractFilter current, {required bool hasMine}) =>
    showFilterSheet(context, _ContractFilterSheet(current: current, hasMine: hasMine));

/// "Tezliklə bitənlər" üçün ən az məbləğ; bağlananda `null`.
Future<int?> showMinAmountSheet(BuildContext context, int current) =>
    showFilterSheet(context, _MinAmountSheet(current: current));

final _digits = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)];

class _ContractFilterSheet extends StatefulWidget {
  const _ContractFilterSheet({required this.current, required this.hasMine});

  final ContractFilter current;
  final bool hasMine;

  @override
  State<_ContractFilterSheet> createState() => _ContractFilterSheetState();
}

class _ContractFilterSheetState extends State<_ContractFilterSheet> {
  late final _buyer = TextEditingController(text: widget.current.buyer);
  late final _supplier = TextEditingController(text: widget.current.supplier);
  late final _min = TextEditingController(text: widget.current.minAmount?.toString());
  late ContractFilter _draft = widget.current;

  @override
  void dispose() {
    for (final c in [_buyer, _supplier, _min]) {
      c.dispose();
    }
    super.dispose();
  }

  void _clear() {
    for (final c in [_buyer, _supplier, _min]) {
      c.clear();
    }
    setState(() => _draft = _draft.copyWith(sort: ContractSort.standard, category: () => null, mine: false));
  }

  void _apply() {
    final min = int.tryParse(_min.text) ?? 0;
    Navigator.of(context).pop(_draft.copyWith(
      buyer: _buyer.text.trim(),
      supplier: _supplier.text.trim(),
      minAmount: () => min > 0 ? min : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ending = widget.current.ending;
    return FilterSheetFrame(
      onClear: _clear,
      onApply: _apply,
      children: [
        FilterSection(
          title: l10n.sortTitle,
          child: ChoiceChips(
            values: ContractSort.valuesFor(ending: ending),
            selected: _draft.sort,
            label: (v) => v.label(l10n, ending: ending),
            onSelected: (v) => setState(() => _draft = _draft.copyWith(sort: v)),
          ),
        ),
        CategoryChoiceSection(
          value: (mine: _draft.mine, code: _draft.category),
          hasMine: widget.hasMine,
          onChanged: (v) => setState(() => _draft = _draft.copyWith(mine: v.mine, category: () => v.code)),
        ),
        const SizedBox(height: 18),
        AppTextField(label: l10n.buyerLabel, controller: _buyer),
        const SizedBox(height: 14),
        AppTextField(label: l10n.supplierLabel, controller: _supplier),
        // "Tezliklə bitənlər"in məbləği hesabda saxlanır və siyahının üstündə dəyişdirilir.
        if (!ending) ...[
          const SizedBox(height: 14),
          AppTextField(
            label: l10n.priceFrom,
            controller: _min,
            keyboardType: TextInputType.number,
            inputFormatters: _digits,
          ),
        ],
      ],
    );
  }
}

class _MinAmountSheet extends StatefulWidget {
  const _MinAmountSheet({required this.current});

  final int current;

  @override
  State<_MinAmountSheet> createState() => _MinAmountSheetState();
}

class _MinAmountSheetState extends State<_MinAmountSheet> {
  late final _amount = TextEditingController(text: widget.current > 0 ? '${widget.current}' : '');

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FilterSheetFrame(
      title: l10n.contractsMinTitle,
      onClear: _amount.clear,
      onApply: () => Navigator.of(context).pop(int.tryParse(_amount.text) ?? 0),
      children: [
        const SizedBox(height: 14),
        AppTextField(
          label: l10n.contractsMinLabel,
          controller: _amount,
          keyboardType: TextInputType.number,
          inputFormatters: _digits,
        ),
        const SizedBox(height: 10),
        Text(l10n.contractsMinHint, style: context.text.bodySmall),
      ],
    );
  }
}
