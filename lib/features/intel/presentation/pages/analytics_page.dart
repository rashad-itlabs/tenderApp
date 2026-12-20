import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/market_analytics.dart';
import '../../domain/repositories/intel_repository.dart';
import '../bloc/availability/intel_availability_bloc.dart';
import '../bloc/detail/intel_detail_bloc.dart';
import '../intel_labels.dart';
import '../widgets/column_chart.dart';
import '../widgets/company_head.dart';
import '../widgets/intel_detail_scaffold.dart';
import '../widgets/intel_parts.dart';

/// Alt menyunun "Analitika" bölməsi: dövlət satınalmaları rəqəmlərlə və Kəşfiyyatın
/// qalan bölmələrinə keçidlər.
class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<AnalyticsBloc>(param1: (period: IntelPeriod.all, category: null))..add(const IntelDetailRefreshed()),
      child: IntelDetailScaffold<MarketAnalytics, AnalyticsQuery>(
        title: context.l10n.navAnalytics,
        isTab: true,
        header: (context, state) => _Filters(state: state),
        sections: _sections,
      ),
    );
  }

  static List<Widget> _sections(BuildContext context, MarketAnalytics a) {
    final l10n = context.l10n;
    final query = context.read<AnalyticsBloc>().state.query;
    return [
      const _Shortcuts(),
      const SizedBox(height: 14),
      if (!a.access.paid) ...[FreeNote(access: a.access), const SizedBox(height: 14)],
      KpiGrid(
        items: [
          Kpi(
            l10n.kpiCompletedTenders,
            Formatters.amount(a.count),
            note: '${l10n.buyersCount(a.buyerCount)}\n${l10n.winnersCount(a.winnerCount)}',
          ),
          Kpi(
            l10n.kpiWinnersTotal,
            l10n.compactMoney(a.total),
            note: l10n.kpiAverage(l10n.compactMoney(a.average)),
          ),
          Kpi(
            l10n.kpiVsEstimate,
            diffText(a.diffPct),
            color: diffColor(context, a.diffPct),
            note: a.diffCount == 0
                ? l10n.estimateUnknown
                : [
                    if (a.saved > 0) l10n.kpiSaved(l10n.compactMoney(a.saved)),
                    l10n.diffOver(a.diffCount),
                  ].join('\n'),
          ),
          Kpi(
            l10n.kpiCancelledTenders,
            Formatters.amount(a.cancelled),
            note: a.cancelShare == null ? null : l10n.kpiCancelShare(percentText(a.cancelShare!)),
          ),
        ],
      ),
      if (a.count == 0)
        EmptyView(
          icon: Icons.query_stats_rounded,
          title: l10n.intelNoResults,
          subtitle: query.category == null ? l10n.intelArchiveLoading : null,
        )
      else ...[
        if (a.timeline.isNotEmpty)
          ChartSection(
            title: switch (a.grain) {
              TimeGrain.day => l10n.chartByDay,
              TimeGrain.week => l10n.chartByWeek,
              TimeGrain.month => l10n.chartByMonth,
            },
            columns: timeColumns(context, a.timeline, countLabel: l10n.tenderCount, grain: a.grain),
          ),
        if (a.season case final season?) _SeasonSection(season: season),
        if (query.category == null)
          CategorySection(
            title: l10n.sectionFields,
            rows: a.categories,
            onTap: (c) => context.read<AnalyticsBloc>().add(
                  IntelDetailQueryChanged((period: query.period, category: c)),
                ),
          ),
        _PriceSection(analytics: a),
        IntelSection(
          title: l10n.sectionLargestBuyers,
          action: l10n.showAll,
          onAction: () => context.push(AppRoutes.buyers),
          child: BarList(
            rows: [
              for (final b in a.buyers)
                _companyRow(
                  context,
                  b,
                  note: '${l10n.tenderCount(b.count)} · ${l10n.winnersCount(b.partners ?? 0)}',
                  route: AppRoutes.buyer,
                ),
            ],
          ),
        ),
        IntelSection(
          title: l10n.sectionTopWinners,
          action: l10n.showAll,
          onAction: () => context.push(AppRoutes.competitors),
          child: BarList(
            rows: [
              for (final w in a.winners)
                _companyRow(
                  context,
                  w,
                  note: '${l10n.winsCount(w.count)} · ${l10n.buyersCount(w.partners ?? 0)}',
                  route: AppRoutes.competitor,
                ),
            ],
          ),
        ),
      ],
      const SourceNote(),
    ];
  }

  static BarRow _companyRow(
    BuildContext context,
    IntelShare row, {
    required String note,
    required String Function(String key) route,
  }) =>
      BarRow(
        label: row.label,
        value: context.l10n.compactMoney(row.amount),
        weight: row.amount,
        note: note,
        onTap: row.key == null ? null : () => context.push(route(row.key!)),
      );
}

/// Keçmiş tenderlər, rəqiblər, sifarişçilər, altında isə planlar, müqavilələr və əlaqələr.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sections = context.select((IntelAvailabilityBloc b) => b.state.sections);
    return Column(
      children: [
        _ShortcutRow(
          items: [
            (Icons.history_rounded, l10n.pastTendersTitle, AppRoutes.pastTenders),
            (Icons.emoji_events_outlined, l10n.competitorsTitle, AppRoutes.competitors),
            (Icons.account_balance_outlined, l10n.buyersTitle, AppRoutes.buyers),
          ],
        ),
        if (sections.plans || sections.contracts || sections.contacts) ...[
          const SizedBox(height: 10),
          _ShortcutRow(
            items: [
              if (sections.plans) (Icons.event_note_outlined, l10n.plansTitle, AppRoutes.plans),
              if (sections.contracts) (Icons.handshake_outlined, l10n.contractsTitle, AppRoutes.contracts),
              if (sections.contacts) (Icons.contact_phone_outlined, l10n.contactsSection, AppRoutes.contacts),
            ],
          ),
        ],
      ],
    );
  }
}

class _ShortcutRow extends StatelessWidget {
  const _ShortcutRow({required this.items});

  final List<(IconData, String, String)> items;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (icon, label, route)) in items.indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                onTap: () => context.push(route),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconBox(icon: icon, size: 34, iconSize: 18),
                    const SizedBox(height: 9),
                    Text(label, style: context.text.titleSmall?.copyWith(fontSize: 12.5, height: 1.25)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Dövr və kateqoriya seçimi.
class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final IntelDetailState<MarketAnalytics, AnalyticsQuery> state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<AnalyticsBloc>();
    final (:period, :category) = state.query;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: PeriodTabs(
            access: state.data?.access,
            period: period,
            onChanged: (p) => bloc.add(IntelDetailQueryChanged((period: p, category: category))),
          ),
        ),
        const SizedBox(height: 12),
        ChipRow(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          children: [
            for (final CategoryCode? c in const [null, ...CategoryCode.values])
              AppChip(
                label: c?.label(l10n) ?? l10n.allCategories,
                style: AppChipStyle.glass,
                selected: c == category,
                onTap: () => bloc.add(IntelDetailQueryChanged((period: period, category: c))),
              ),
          ],
        ),
      ],
    );
  }
}

class _SeasonSection extends StatelessWidget {
  const _SeasonSection({required this.season});

  final Seasonality season;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final months = season.months;
    var peak = 0;
    for (final (i, m) in months.indexed) {
      if (m.share > months[peak].share) peak = i;
    }
    return ChartSection(
      title: l10n.seasonTitle,
      hint: l10n.seasonHint(season.fromYear, season.toYear),
      formatTick: percentText,
      initialIndex: peak,
      newestFirst: false,
      columns: [
        for (final m in months)
          ChartColumn(
            value: m.share,
            axisLabel: DateFormat('LLL', locale).format(DateTime(2000, m.month)),
            title: '${DateFormat('LLLL', locale).format(DateTime(2000, m.month))}: ${percentText(m.share)}',
            detail: l10n.seasonAverage(m.averageCount.round()),
          ),
      ],
    );
  }
}

/// Qiymət aralıqlarının saydakı və məbləğdəki payı.
class _PriceSection extends StatelessWidget {
  const _PriceSection({required this.analytics});

  final MarketAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IntelSection(
      title: l10n.sectionWinnerPrices,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, row) in analytics.prices.indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text(row.label, style: context.text.titleSmall?.copyWith(fontSize: 13.5))),
                Text(l10n.tenderCount(row.count), style: context.text.bodySmall),
              ],
            ),
            const SizedBox(height: 6),
            _Share(label: l10n.shareByCount, value: row.share ?? 0),
            const SizedBox(height: 4),
            _Share(label: l10n.shareByAmount, value: row.amountShare ?? 0),
          ],
          if (analytics.unpriced > 0) ...[
            const SizedBox(height: 14),
            Text(l10n.unpricedNote(analytics.unpriced), style: context.text.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _Share extends StatelessWidget {
  const _Share({required this.label, required this.value});

  final String label;

  /// Faizlə; zolağın tam uzunluğu 100%-dir.
  final double value;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          SizedBox(width: 76, child: Text(label, style: context.text.bodySmall)),
          Expanded(child: AppProgressBar(value: value / 100)),
          SizedBox(
            width: 52,
            child: Text(
              percentText(value),
              textAlign: TextAlign.end,
              style: context.text.labelMedium?.copyWith(fontSize: 12.5),
            ),
          ),
        ],
      );
}
