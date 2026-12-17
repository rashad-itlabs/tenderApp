import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../domain/entities/past_tender.dart';
import '../bloc/list/intel_list_bloc.dart';
import '../intel_labels.dart';
import '../widgets/intel_filter_sheets.dart';
import '../widgets/intel_list_scaffold.dart';
import '../widgets/intel_parts.dart';
import '../widgets/past_tender_card.dart';

/// Keçmiş tenderlər: qalib, qalib qiyməti və smetadan fərq.
class PastTendersPage extends StatelessWidget {
  const PastTendersPage({super.key, this.filter = const PastTenderFilter()});

  /// Profildən keçiddə şirkət şərti ilə açılır.
  final PastTenderFilter filter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PastTendersBloc>(param1: filter)..add(const IntelListRefreshed()),
      child: const _PastTendersView(),
    );
  }
}

class _PastTendersView extends StatelessWidget {
  const _PastTendersView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PastTendersBloc>();
    return IntelListScaffold<PastTender, PastTenderFilter>(
      title: l10n.pastTendersTitle,
      searchHint: l10n.pastSearchHint,
      activeCount: (f) => f.activeCount,
      editFilter: (f) => showPastTenderFilterSheet(context, f),
      resetFilter: (f) => PastTenderFilter(cancelled: f.cancelled),
      tabs: (state) => SegmentedTabs(
        onHeader: true,
        selectedIndex: state.filter.cancelled ? 1 : 0,
        onChanged: (i) => bloc.add(IntelListFilterChanged(state.filter.withCancelled(cancelled: i == 1))),
        items: [SegmentItem(l10n.pastCompleted), SegmentItem(l10n.pastCancelled)],
      ),
      summary: (state) => [
        if (state.filter.companyName case final name?) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: _CompanyCondition(
              name: name,
              onRemove: () => bloc.add(IntelListFilterChanged(state.filter.withoutCompany())),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (state.page case final page? when page.total > 0) _Totals(state: state),
      ],
      itemBuilder: (tender) => PastTenderCard(tender: tender),
    );
  }
}

/// Yalnız bir şirkətin nəticələri göstərilir; toxunanda şərt götürülür.
class _CompanyCondition extends StatelessWidget {
  const _CompanyCondition({required this.name, required this.onRemove});

  final String name;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
          ),
          const SizedBox(width: 10),
          AppChip(dense: true, label: context.l10n.commonClear, icon: Icons.close_rounded, onTap: onRemove),
        ],
      );
}

class _Totals extends StatelessWidget {
  const _Totals({required this.state});

  final IntelListState<PastTender, PastTenderFilter> state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cancelled = state.filter.cancelled;
    final page = state.page!;
    final totals = page.totals!;
    return KpiGrid(
      items: [
        Kpi(cancelled ? l10n.kpiCancelledTenders : l10n.kpiCompletedTenders, Formatters.amount(page.total)),
        Kpi(cancelled ? l10n.kpiEstimateTotal : l10n.kpiWinnersTotal, l10n.compactMoney(totals.amount)),
        Kpi(cancelled ? l10n.kpiEstimateAverage : l10n.kpiWinnersAverage, l10n.compactMoney(totals.average)),
        if (!cancelled)
          Kpi(
            l10n.kpiVsEstimate,
            diffText(totals.diffPct),
            color: diffColor(context, totals.diffPct),
            note: totals.saved > 0 ? l10n.kpiSaved(l10n.compactMoney(totals.saved)) : null,
          ),
      ],
    );
  }
}
