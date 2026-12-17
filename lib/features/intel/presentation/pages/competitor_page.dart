import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/past_tender.dart';
import '../../domain/repositories/intel_repository.dart';
import '../bloc/detail/intel_detail_bloc.dart';
import '../bloc/follows/follows_bloc.dart';
import '../intel_labels.dart';
import '../widgets/company_head.dart';
import '../widgets/follow_button.dart';
import '../widgets/intel_detail_scaffold.dart';
import '../widgets/intel_parts.dart';

/// Rəqibin profili: qələbələri, sifarişçiləri, qiymətləri.
class CompetitorPage extends StatelessWidget {
  const CompetitorPage({super.key, required this.companyKey});

  final String companyKey;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final follows = context.read<FollowsBloc>();
        if (follows.state.status != LoadStatus.success) follows.add(const FollowsStarted());
        return sl<CompetitorBloc>(param1: (key: companyKey, period: IntelPeriod.all))..add(const IntelDetailRefreshed());
      },
      child: FollowFeedback(
        child: IntelDetailScaffold<CompetitorProfile, CompanyQuery>(
          title: context.l10n.competitorsTitle,
          header: (context, state) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: PeriodTabs(
              access: state.data?.access,
              period: state.query.period,
              onChanged: (p) => context
                  .read<CompetitorBloc>()
                  .add(IntelDetailQueryChanged((key: companyKey, period: p))),
            ),
          ),
          sections: _sections,
        ),
      ),
    );
  }

  static List<Widget> _sections(BuildContext context, CompetitorProfile c) {
    final l10n = context.l10n;
    void openAll() => context.push(
          AppRoutes.pastTenders,
          extra: PastTenderFilter(winnerKey: c.key, companyName: c.name),
        );
    return [
      if (!c.access.paid) ...[FreeNote(access: c.access), const SizedBox(height: 14)],
      CompanyHead(
        icon: Icons.emoji_events_outlined,
        name: c.name,
        aliases: c.aliases,
        trailing: FollowButton(companyKey: c.key, name: c.name),
      ),
      if (c.wins == 0)
        EmptyView(
          icon: Icons.query_stats_rounded,
          title: l10n.intelNoResults,
          subtitle: c.access.paid ? null : l10n.intelNoResultsFree,
        )
      else ...[
        const SizedBox(height: 14),
        KpiGrid(
          items: [
            Kpi(
              l10n.kpiWins,
              Formatters.amount(c.wins),
              note: [
                if (c.firstWin case final d?) '${l10n.kpiFirstWin}: ${Formatters.date(d)}',
                if (c.lastWin case final d?) l10n.lastWinOn(Formatters.date(d)),
              ].join('\n'),
            ),
            Kpi(l10n.sortTotal, l10n.compactMoney(c.total), note: l10n.categoriesCount(c.categoryCount)),
            Kpi(
              l10n.kpiWinnersAverage,
              l10n.compactMoneyOrDash(c.average),
              note: c.median == null ? null : l10n.kpiMedian(l10n.compactMoney(c.median!)),
            ),
            Kpi(
              l10n.kpiVsEstimate,
              diffText(c.diffPct),
              color: diffColor(context, c.diffPct),
              note: c.diffCount > 0 ? l10n.diffOver(c.diffCount) : l10n.estimateUnknown,
            ),
            Kpi(l10n.buyersTitle, Formatters.amount(c.buyerCount)),
            Kpi(
              l10n.kpiPriceRange,
              c.minPrice == null ? '—' : '${l10n.compactMoneyOrDash(c.minPrice)} – ${l10n.compactMoneyOrDash(c.maxPrice)}',
            ),
          ],
        ),
        if (c.monthly.length > 1)
          ChartSection(
            title: l10n.chartMonthlyWins,
            columns: timeColumns(context, c.monthly, countLabel: l10n.winsCount),
          ),
        IntelSection(
          title: l10n.sectionTopBuyers,
          child: BarList(
            rows: [
              for (final b in c.buyers)
                BarRow(
                  label: b.label,
                  value: l10n.compactMoney(b.amount),
                  weight: b.amount,
                  note: l10n.winsCount(b.count),
                  onTap: b.key == null ? null : () => context.push(AppRoutes.buyer(b.key!)),
                ),
            ],
          ),
        ),
        CategorySection(title: l10n.categoriesTitle, rows: c.categories),
        IntelSection(
          title: l10n.sectionPriceBuckets,
          child: BarList(
            rows: [
              for (final b in c.priceBuckets)
                BarRow(label: b.label, value: Formatters.amount(b.count), weight: b.count.toDouble()),
            ],
          ),
        ),
        RecentSection(title: l10n.sectionRecentWins, tenders: c.recent, onAll: openAll),
      ],
      const SourceNote(),
    ];
  }
}
