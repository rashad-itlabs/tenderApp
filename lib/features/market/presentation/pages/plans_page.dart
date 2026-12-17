import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../intel/presentation/widgets/intel_list_scaffold.dart';
import '../../../intel/presentation/widgets/intel_parts.dart';
import '../../domain/entities/purchase_plan.dart';
import '../bloc/market_blocs.dart';
import '../bloc/plan_follows/plan_follows_bloc.dart';
import '../market_labels.dart';
import '../widgets/month_strip.dart';
import '../widgets/plan_card.dart';
import '../widgets/plan_filter_sheet.dart';

/// Satınalma planları: dövlət təşkilatlarının tender elan etməzdən əvvəl planlaşdırdıqları.
class PlansPage extends StatelessWidget {
  const PlansPage({super.key, this.filter = const PlanFilter()});

  /// Müqavilədən və təşkilatdan keçiddə şərtlə açılır.
  final PlanFilter filter;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<PlansBloc>(param1: filter)..add(const IntelListRefreshed())),
        BlocProvider(create: (_) => sl<PlanFollowsBloc>()),
      ],
      child: const _PlansView(),
    );
  }
}

extension on PlansState {
  PlanPage? get plans => page as PlanPage?;
}

class _PlansView extends StatelessWidget {
  const _PlansView();

  void _onFollowChanged(BuildContext context, PlanFollowsState state) {
    final l10n = context.l10n;
    final (:followed, :failure) = state.change!.value;
    final alerts = context.read<PlansBloc>().state.plans?.alerts ?? false;
    context.showSnack(
      failure?.localize(l10n) ??
          (!followed ? l10n.followRemoved : (alerts ? l10n.planFollowedAlert : l10n.planFollowed)),
      tone: failure == null ? SnackTone.success : SnackTone.error,
    );
  }

  static EmptyNote? _empty(AppLocalizations l10n, PlansState state) {
    final page = state.plans;
    if (page != null && !page.ready) return (icon: Icons.hourglass_empty_rounded, title: l10n.marketLoading, hint: null);
    if (!state.filter.followed) return null;
    return (icon: Icons.bookmark_border_rounded, title: l10n.plansFollowedEmpty, hint: l10n.plansFollowedHint);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PlansBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<PlansBloc, PlansState>(
          listenWhen: (prev, curr) => curr.page != null && prev.page != curr.page,
          listener: (context, state) =>
              context.read<PlanFollowsBloc>().add(PlanFollowsCounted(state.plans!.followCount)),
        ),
        BlocListener<PlanFollowsBloc, PlanFollowsState>(
          listenWhen: (prev, curr) => curr.change != null && prev.change != curr.change,
          listener: _onFollowChanged,
        ),
      ],
      child: IntelListScaffold<PlanLine, PlanFilter>(
        title: l10n.plansTitle,
        searchHint: l10n.plansSearchHint,
        activeCount: (f) => f.activeCount,
        editFilter: (f) => showPlanFilterSheet(context, f, hasMine: bloc.state.plans?.hasMine ?? false),
        resetFilter: (f) => PlanFilter(year: f.year, followed: f.followed),
        freeNote: (_) => l10n.plansFreeNote,
        // Paketsiz hesabda və izlənənlərdə server şərtlərə baxmır.
        searchable: (state) => !state.filter.followed && (state.page?.access.paid ?? true),
        empty: (state) => _empty(l10n, state),
        // İzləmək paket tələb edir.
        tabs: (state) => state.page?.access.paid == false
            ? null
            : BlocSelector<PlanFollowsBloc, PlanFollowsState, int>(
                selector: (follows) => follows.count,
                builder: (_, count) => SegmentedTabs(
                  onHeader: true,
                  selectedIndex: state.filter.followed ? 1 : 0,
                  onChanged: (i) => (i == 1) == state.filter.followed
                      ? null
                      : bloc.add(IntelListFilterChanged(state.filter.copyWith(followed: i == 1))),
                  items: [SegmentItem(l10n.plansTabAll), SegmentItem(l10n.plansTabFollowed, badge: count)],
                ),
              ),
        // Bölmə dəyişəndə köhnə cavab yenisi gələnə qədər qalır: onun rəqəmləri bu bölməyə aid deyil.
        summary: (state) => [
          if (state.plans case final page? when page.followed == state.filter.followed || !page.access.paid)
            _Summary(filter: state.filter, page: page),
        ],
        itemBuilder: (line) => PlanCard(
          key: ValueKey(line.id),
          line: line,
          hasHistory: bloc.state.plans?.hasHistory ?? false,
          shownBuyerKey: bloc.state.filter.buyerKey,
        ),
      ),
    );
  }
}

/// Siyahının üstü: illər, aylar və toxunanda siyahını daraldan rəqəmlər.
class _Summary extends StatelessWidget {
  const _Summary({required this.filter, required this.page});

  final PlanFilter filter;
  final PlanPage page;

  String _total(AppLocalizations l10n) {
    final value = Formatters.amount(page.total);
    return page.followed
        ? l10n.plansFollowing(page.total, value)
        : page.begun
            ? l10n.plansInPlan(page.total, value)
            : l10n.plansPlanned(page.total, value);
  }

  PlanFilter _pressed(PlanTile tile) => switch (tile.kind) {
        PlanTileKind.mine => filter.copyWith(mine: !tile.selected, category: () => null),
        PlanTileKind.openToAll => filter.copyWith(openToAll: !tile.selected, method: () => null),
        PlanTileKind.added => filter.copyWith(addedDays: () => tile.selected ? null : tile.days),
        PlanTileKind.buyers => filter,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PlansBloc>();
    void show(PlanFilter filter) => bloc.add(IntelListFilterChanged(filter));
    final paid = page.access.paid;
    final buyers = page.tiles.where((t) => t.kind == PlanTileKind.buyers).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (filter.buyerKey != null && paid && !page.followed) ...[
          CompanyCondition(
            name: page.buyerName ?? filter.buyerKey!,
            onRemove: () => show(filter.copyWith(buyerKey: () => null)),
          ),
          const SizedBox(height: 12),
        ],
        if (page.months.isNotEmpty) ...[
          AppCard(
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: [
                      Expanded(child: Text('${l10n.plansByMonth}, ${page.year}', style: context.text.titleSmall)),
                      if (filter.month != null && paid)
                        AppLink(label: l10n.plansWholeYear, onTap: () => show(filter.copyWith(month: () => null))),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                MonthStrip(
                  key: ValueKey(page.year),
                  year: page.year,
                  months: page.months,
                  selected: paid ? filter.month : null,
                  onSelected: paid ? (month) => show(filter.copyWith(month: () => month)) : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (paid && !page.followed) ...[
          ChipRow(
            children: [
              if (page.years.length > 1)
                for (final (:year, count: _) in page.years.reversed)
                  AppChip(
                    label: '$year',
                    selected: year == page.year,
                    onTap: () => year == page.year ? null : show(filter.copyWith(year: () => year, month: () => null)),
                  ),
              for (final tile in page.tiles)
                if (tile.label(l10n) case final label?)
                  AppChip(
                    label: label,
                    count: tile.count,
                    style: AppChipStyle.soft,
                    selected: tile.selected,
                    onTap: tile.enabled ? () => show(_pressed(tile)) : null,
                  ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (page.total > 0)
          Text.rich(
            TextSpan(
              text: _total(l10n),
              style: TextStyle(color: context.palette.textPrimary, fontWeight: FontWeight.w800),
              children: [
                if (buyers != null)
                  TextSpan(
                    text: ' · ${l10n.organisationsCount(buyers.count)}',
                    style: TextStyle(color: context.palette.textSecondary, fontWeight: FontWeight.w500),
                  ),
              ],
            ),
            style: context.text.bodyMedium,
          ),
      ],
    );
  }
}
