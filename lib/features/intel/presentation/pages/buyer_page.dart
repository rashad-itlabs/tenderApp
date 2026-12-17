import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/past_tender.dart';
import '../../domain/repositories/intel_repository.dart';
import '../bloc/detail/intel_detail_bloc.dart';
import '../intel_labels.dart';
import '../widgets/company_head.dart';
import '../widgets/intel_detail_scaffold.dart';
import '../widgets/intel_parts.dart';

/// Sifarişçi təşkilatın profili: açıq tenderləri, nəticələri, təchizatçıları.
class BuyerPage extends StatelessWidget {
  const BuyerPage({super.key, required this.buyerKey});

  final String buyerKey;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<BuyerBloc>(param1: (key: buyerKey, period: IntelPeriod.all))..add(const IntelDetailRefreshed()),
      child: IntelDetailScaffold<BuyerProfile, CompanyQuery>(
        title: context.l10n.buyersTitle,
        header: (context, state) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: PeriodTabs(
            access: state.data?.access,
            period: state.query.period,
            onChanged: (p) =>
                context.read<BuyerBloc>().add(IntelDetailQueryChanged((key: buyerKey, period: p))),
          ),
        ),
        sections: _sections,
      ),
    );
  }

  static List<Widget> _sections(BuildContext context, BuyerProfile b) {
    final l10n = context.l10n;
    void openAll({bool cancelled = false}) => context.push(
          AppRoutes.pastTenders,
          extra: PastTenderFilter(buyerKey: b.key, companyName: b.name, cancelled: cancelled),
        );
    return [
      if (!b.access.paid) ...[FreeNote(access: b.access), const SizedBox(height: 14)],
      CompanyHead(
        icon: Icons.apartment_rounded,
        name: b.name,
        subtitle: b.voens.isEmpty ? l10n.voenUnknown : l10n.voenLabel(b.voens.join(', ')),
        aliases: b.aliases,
      ),
      if (b.openCount > 0) _OpenTenders(profile: b),
      if (!b.hasResults)
        EmptyView(
          icon: Icons.query_stats_rounded,
          title: l10n.intelNoResults,
          subtitle: b.access.paid ? null : l10n.intelNoResultsFree,
        )
      else ...[
        const SizedBox(height: 14),
        KpiGrid(
          items: [
            Kpi(
              l10n.kpiCompleted,
              Formatters.amount(b.completed),
              note: b.lastResult == null ? null : l10n.lastResultOn(Formatters.date(b.lastResult!)),
            ),
            Kpi(
              l10n.kpiCancelled,
              Formatters.amount(b.cancelled),
              note: b.rate == null ? null : '${l10n.sortRate}: ${b.rate!.round()}%',
            ),
            Kpi(l10n.kpiContracts, l10n.compactMoney(b.total)),
            Kpi(l10n.kpiAverageContract, l10n.compactMoneyOrDash(b.average)),
            Kpi(
              l10n.kpiVsEstimate,
              diffText(b.diffPct),
              color: diffColor(context, b.diffPct),
              note: b.diffCount > 0 ? l10n.diffOver(b.diffCount) : l10n.estimateUnknown,
            ),
            Kpi(
              l10n.kpiSuppliers,
              Formatters.amount(b.supplierCount),
              note: b.topShare == null ? null : l10n.kpiTopShare('${b.topShare!.round()}%'),
            ),
          ],
        ),
        if (b.monthly.length > 1)
          ChartSection(
            title: l10n.chartMonthlyPurchases,
            columns: timeColumns(context, b.monthly, countLabel: l10n.tenderCount),
          ),
        if (b.suppliers.isNotEmpty)
          IntelSection(
            title: l10n.sectionSuppliers,
            child: BarList(
              rows: [
                for (final s in b.suppliers)
                  BarRow(
                    label: s.label,
                    value: l10n.compactMoney(s.amount),
                    weight: s.amount,
                    note: [if (s.share case final v?) percentText(v), l10n.winsCount(s.count)].join(' · '),
                    onTap: s.key == null ? null : () => context.push(AppRoutes.competitor(s.key!)),
                  ),
              ],
            ),
          ),
        if (b.categories.isNotEmpty) CategorySection(title: l10n.categoriesTitle, rows: b.categories),
        if (b.cancelReasons.isNotEmpty)
          IntelSection(
            title: l10n.sectionCancelReasons,
            action: l10n.showAll,
            onAction: () => openAll(cancelled: true),
            child: BarList(
              rows: [
                for (final r in b.cancelReasons)
                  BarRow(label: r.label, value: Formatters.amount(r.count), weight: r.count.toDouble()),
              ],
            ),
          ),
        if (b.recent.isNotEmpty) RecentSection(title: l10n.sectionRecentResults, tenders: b.recent, onAll: openAll),
      ],
      const SourceNote(),
    ];
  }
}

/// Hazırda təklif qəbul edən tenderlər; siyahı yalnız paketlə gəlir.
class _OpenTenders extends StatelessWidget {
  const _OpenTenders({required this.profile});

  final BuyerProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tenders = profile.openTenders;
    return IntelSection(
      title: '${l10n.sectionOpenTenders} (${profile.openCount})',
      child: tenders.isEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.openTendersLocked, style: context.text.bodyMedium),
                AppLink(label: l10n.choosePlan, onTap: () => context.push(AppRoutes.pricing)),
              ],
            )
          : Column(
              children: [
                for (final (i, t) in tenders.indexed) ...[
                  if (i > 0) const Divider(height: 17),
                  InkWell(
                    onTap: () => context.push(AppRoutes.tender(t.id)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.titleSmall?.copyWith(fontSize: 13.5),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  if (t.deadline case final d?) l10n.deadlineAt(Formatters.date(d)),
                                  if (t.budget case final v?) Formatters.money(v),
                                ].join(' · '),
                                style: context.text.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: context.palette.textMuted),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
