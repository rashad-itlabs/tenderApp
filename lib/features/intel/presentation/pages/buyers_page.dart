import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/misc.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../bloc/list/intel_list_bloc.dart';
import '../intel_labels.dart';
import '../widgets/intel_filter_sheets.dart';
import '../widgets/intel_list_scaffold.dart';
import '../widgets/intel_parts.dart';

/// Sifarişçilər: tender elan edən təşkilatlar.
class BuyersPage extends StatelessWidget {
  const BuyersPage({super.key});

  static const _initial = CompanyFilter(sort: BuyerSort.total);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BuyersBloc>(param1: _initial)..add(const IntelListRefreshed()),
      child: const _BuyersView(),
    );
  }
}

class _BuyersView extends StatelessWidget {
  const _BuyersView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<BuyersBloc>();
    return IntelListScaffold<Buyer, CompanyFilter<BuyerSort>>(
      title: l10n.buyersTitle,
      searchHint: l10n.buyerSearchHint,
      activeCount: (f) => (f.sort == BuyerSort.total ? 0 : 1) + (f.minimum == 0 ? 0 : 1),
      editFilter: (f) => showCompanyFilterSheet(
        context,
        current: f,
        sorts: BuyerSort.values,
        sortLabel: (s) => s.label(l10n),
        minimumLabel: l10n.minPurchases,
      ),
      resetFilter: (f) => CompanyFilter(sort: BuyerSort.total, period: f.period),
      tabs: (state) => PeriodTabs(
        access: state.page?.access,
        period: state.filter.period,
        onChanged: (p) => bloc.add(IntelListFilterChanged(state.filter.copyWith(period: p))),
      ),
      summary: (state) => [
        if (state.page case final page?) FoundLabel(count: l10n.organisationsCount(page.total)),
      ],
      itemBuilder: (buyer) => _BuyerCard(buyer: buyer),
    );
  }
}

class _BuyerCard extends StatelessWidget {
  const _BuyerCard({required this.buyer});

  final Buyer buyer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final b = buyer;
    final rate = b.rate;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      onTap: () => context.push(AppRoutes.buyer(b.key)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(b.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
          const SizedBox(height: 3),
          Text(
            [
              if (b.voens.isNotEmpty) l10n.voenLabel(b.voens.join(', ')),
              l10n.suppliersCount(b.supplierCount),
              if (b.lastResult case final d?) l10n.lastResultOn(Formatters.date(d)),
            ].join(' · '),
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 10),
          Text(l10n.compactMoney(b.total), style: context.text.titleMedium),
          const SizedBox(height: 8),
          if (rate != null) ...[AppProgressBar(value: rate / 100), const SizedBox(height: 6)],
          Text(
            [
              if (rate != null) '${l10n.sortRate}: ${rate.round()}%',
              '${l10n.kpiCompleted}: ${Formatters.amount(b.completed)}',
              '${l10n.kpiCancelled}: ${Formatters.amount(b.cancelled)}',
            ].join(' · '),
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}
