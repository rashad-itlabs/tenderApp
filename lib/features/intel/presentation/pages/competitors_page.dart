import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../bloc/follows/follows_bloc.dart';
import '../bloc/list/intel_list_bloc.dart';
import '../intel_labels.dart';
import '../widgets/follow_button.dart';
import '../widgets/intel_filter_sheets.dart';
import '../widgets/intel_list_scaffold.dart';
import '../widgets/intel_parts.dart';

/// Rəqiblər: dövlət satınalmalarında qalib gələn şirkətlər.
class CompetitorsPage extends StatelessWidget {
  const CompetitorsPage({super.key});

  static const _initial = CompanyFilter(sort: CompetitorSort.total);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        context.read<FollowsBloc>().add(const FollowsStarted());
        return sl<CompetitorsBloc>(param1: _initial)..add(const IntelListRefreshed());
      },
      child: const FollowFeedback(child: _CompetitorsView()),
    );
  }
}

class _CompetitorsView extends StatelessWidget {
  const _CompetitorsView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<CompetitorsBloc>();
    return IntelListScaffold<Competitor, CompanyFilter<CompetitorSort>>(
      title: l10n.competitorsTitle,
      searchHint: l10n.competitorSearchHint,
      activeCount: (f) => (f.sort == CompetitorSort.total ? 0 : 1) + (f.minimum == 0 ? 0 : 1),
      editFilter: (f) => showCompanyFilterSheet(
        context,
        current: f,
        sorts: CompetitorSort.values,
        sortLabel: (s) => s.label(l10n),
        minimumLabel: l10n.minWins,
      ),
      resetFilter: (f) => CompanyFilter(sort: CompetitorSort.total, period: f.period),
      tabs: (state) => PeriodTabs(
        access: state.page?.access,
        period: state.filter.period,
        onChanged: (p) => bloc.add(IntelListFilterChanged(state.filter.copyWith(period: p))),
      ),
      summary: (state) => [
        const _Followed(),
        if (state.page case final page?) FoundLabel(count: l10n.companiesCount(page.total)),
      ],
      itemBuilder: (company) => _CompetitorCard(company: company),
    );
  }
}

/// İzlənən şirkətlər və paketin limiti.
class _Followed extends StatelessWidget {
  const _Followed();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<FollowsBloc>().state;
    if (state.status != LoadStatus.success || state.locked) return const SizedBox.shrink();
    final limit = state.limit;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(l10n.followedCompanies, style: context.text.titleSmall)),
                      Text(
                        limit == null ? '${state.names.length}' : '${state.names.length} / $limit',
                        style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(state.names.isEmpty ? l10n.followIntro : l10n.followedHint, style: context.text.bodySmall),
                ],
              ),
            ),
            if (state.names.isNotEmpty) ...[
              const SizedBox(height: 12),
              ChipRow(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final MapEntry(:key, :value) in state.names.entries)
                    AppChip(label: value, style: AppChipStyle.soft, onTap: () => context.push(AppRoutes.competitor(key))),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CompetitorCard extends StatelessWidget {
  const _CompetitorCard({required this.company});

  final Competitor company;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = company;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      onTap: () => context.push(AppRoutes.competitor(c.key)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
          const SizedBox(height: 3),
          Text(
            [
              l10n.winsCount(c.wins),
              l10n.buyersCount(c.buyerCount),
              if (c.lastWin case final d?) l10n.lastWinOn(Formatters.date(d)),
            ].join(' · '),
            style: context.text.bodySmall,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.compactMoney(c.total), style: context.text.titleMedium),
                    if (c.average case final average?)
                      Text(l10n.kpiAverage(l10n.compactMoney(average)), style: context.text.bodySmall),
                  ],
                ),
              ),
              FollowButton(companyKey: c.key, name: c.name),
            ],
          ),
        ],
      ),
    );
  }
}
