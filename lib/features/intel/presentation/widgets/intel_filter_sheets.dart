import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/filter_section.dart';
import '../../../../core/widgets/misc.dart';
import '../../../tenders/domain/entities/tender.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/past_tender.dart';
import '../intel_labels.dart';

Future<F?> _showSheet<F>(BuildContext context, Widget sheet) => showModalBottomSheet<F>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => sheet,
    );

/// Rəqiblər və sifarişçilər: sıralama və ən az nəticə sayı.
Future<CompanyFilter<S>?> showCompanyFilterSheet<S extends Enum>(
  BuildContext context, {
  required CompanyFilter<S> current,
  required List<S> sorts,
  required String Function(S sort) sortLabel,
  required String minimumLabel,
}) =>
    _showSheet(
      context,
      _CompanyFilterSheet<S>(current: current, sorts: sorts, sortLabel: sortLabel, minimumLabel: minimumLabel),
    );

Future<PastTenderFilter?> showPastTenderFilterSheet(BuildContext context, PastTenderFilter current) =>
    _showSheet(context, _PastTenderFilterSheet(current: current));

/// Filtr pəncərəsinin çərçivəsi: başlıq, sürüşən məzmun və altda düymə.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.children, required this.onClear, required this.onApply});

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
                  Expanded(child: Text(l10n.filtersTitle, style: context.text.headlineSmall)),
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
class _Choice<T> extends StatelessWidget {
  const _Choice({required this.values, required this.selected, required this.label, required this.onSelected});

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

class _CompanyFilterSheet<S extends Enum> extends StatefulWidget {
  const _CompanyFilterSheet({
    required this.current,
    required this.sorts,
    required this.sortLabel,
    required this.minimumLabel,
  });

  final CompanyFilter<S> current;
  final List<S> sorts;
  final String Function(S sort) sortLabel;
  final String minimumLabel;

  @override
  State<_CompanyFilterSheet<S>> createState() => _CompanyFilterSheetState<S>();
}

class _CompanyFilterSheetState<S extends Enum> extends State<_CompanyFilterSheet<S>> {
  static const _minimums = [0, 3, 10, 50, 100];

  late CompanyFilter<S> _draft = widget.current;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SheetFrame(
      onClear: () => setState(() => _draft = _draft.copyWith(sort: widget.sorts.first, minimum: 0)),
      onApply: () => Navigator.of(context).pop(_draft),
      children: [
        FilterSection(
          title: l10n.sortTitle,
          child: _Choice(
            values: widget.sorts,
            selected: _draft.sort,
            label: widget.sortLabel,
            onSelected: (v) => setState(() => _draft = _draft.copyWith(sort: v)),
          ),
        ),
        FilterSection(
          title: widget.minimumLabel,
          child: _Choice(
            values: _minimums,
            selected: _draft.minimum,
            label: (v) => v == 0 ? l10n.commonAll : '$v',
            onSelected: (v) => setState(() => _draft = _draft.copyWith(minimum: v)),
          ),
        ),
      ],
    );
  }
}

class _PastTenderFilterSheet extends StatefulWidget {
  const _PastTenderFilterSheet({required this.current});

  final PastTenderFilter current;

  @override
  State<_PastTenderFilterSheet> createState() => _PastTenderFilterSheetState();
}

class _PastTenderFilterSheetState extends State<_PastTenderFilterSheet> {
  late final _winner = TextEditingController(text: widget.current.winner);
  late final _buyer = TextEditingController(text: widget.current.buyer);
  late final _min = TextEditingController(text: _amount(widget.current.minPrice));
  late final _max = TextEditingController(text: _amount(widget.current.maxPrice));
  late PastTenderSort _sort = widget.current.sort;
  late CategoryCode? _category = widget.current.category;
  late ProcurementType? _type = widget.current.type;
  late DateTime? _from = widget.current.from;
  late DateTime? _to = widget.current.to;

  static String _amount(double? v) => v == null ? '' : v.round().toString();

  @override
  void dispose() {
    for (final c in [_winner, _buyer, _min, _max]) {
      c.dispose();
    }
    super.dispose();
  }

  void _clear() {
    for (final c in [_winner, _buyer, _min, _max]) {
      c.clear();
    }
    setState(() {
      _sort = PastTenderSort.newest;
      _category = null;
      _type = null;
      _from = _to = null;
    });
  }

  void _apply() {
    final current = widget.current;
    var (min, max) = (double.tryParse(_min.text), double.tryParse(_max.text));
    if (min != null && max != null && min > max) (min, max) = (max, min);
    Navigator.of(context).pop(PastTenderFilter(
      cancelled: current.cancelled,
      query: current.query,
      winnerKey: current.winnerKey,
      buyerKey: current.buyerKey,
      companyName: current.companyName,
      winner: _winner.text.trim(),
      buyer: _buyer.text.trim(),
      category: _category,
      type: _type,
      minPrice: min,
      maxPrice: max,
      from: _from,
      to: _to,
      sort: _sort,
    ));
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      // Arxiv 2019-cu ildən başlayır.
      firstDate: DateTime(2019),
      lastDate: now,
      initialDateRange: _from == null || _to == null ? null : DateTimeRange(start: _from!, end: _to!),
    );
    if (range != null && mounted) {
      setState(() {
        _from = range.start;
        _to = range.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cancelled = widget.current.cancelled;
    final digits = [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(12)];
    return _SheetFrame(
      onClear: _clear,
      onApply: _apply,
      children: [
        FilterSection(
          title: l10n.sortTitle,
          child: _Choice(
            values: [
              for (final v in PastTenderSort.values)
                if (!cancelled || v != PastTenderSort.savings) v,
            ],
            selected: _sort,
            label: (v) => v.label(l10n),
            onSelected: (v) => setState(() => _sort = v),
          ),
        ),
        FilterSection(
          title: l10n.filterCategory,
          child: _Choice<CategoryCode?>(
            values: const [null, ...CategoryCode.values],
            selected: _category,
            label: (v) => v?.label(l10n) ?? l10n.commonAll,
            onSelected: (v) => setState(() => _category = v),
          ),
        ),
        FilterSection(
          title: l10n.filterType,
          child: _Choice<ProcurementType?>(
            values: const [null, ...PastTenderFilter.types],
            selected: _type,
            label: (v) => v?.label(l10n) ?? l10n.commonAll,
            onSelected: (v) => setState(() => _type = v),
          ),
        ),
        const SizedBox(height: 18),
        if (!cancelled) ...[AppTextField(label: l10n.winnerLabel, controller: _winner), const SizedBox(height: 14)],
        AppTextField(label: l10n.buyerLabel, controller: _buyer),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: l10n.priceFrom,
                controller: _min,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                label: l10n.priceTo,
                controller: _max,
                keyboardType: TextInputType.number,
                inputFormatters: digits,
              ),
            ),
          ],
        ),
        FilterSection(
          title: l10n.dateRange,
          child: ChipWrap(
            children: [
              AppChip(
                label: _from == null || _to == null
                    ? l10n.dateRangeAny
                    : '${Formatters.date(_from!)} – ${Formatters.date(_to!)}',
                style: AppChipStyle.soft,
                selected: _from != null,
                icon: Icons.calendar_month_outlined,
                onTap: _pickDates,
              ),
              if (_from != null)
                AppChip(
                  label: l10n.commonClear,
                  style: AppChipStyle.soft,
                  onTap: () => setState(() => _from = _to = null),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
