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
import '../../../intel/presentation/intel_labels.dart';
import '../../../intel/presentation/widgets/intel_list_scaffold.dart';
import '../../../intel/presentation/widgets/intel_parts.dart';
import '../../domain/entities/contract.dart';
import '../bloc/contract_prefs/contract_prefs_bloc.dart';
import '../bloc/market_blocs.dart';
import '../market_labels.dart';
import '../widgets/contract_card.dart';
import '../widgets/contract_sheets.dart';

/// Müqavilələr: dövlət təşkilatlarının bağladıqları və tezliklə bitənlər.
class ContractsPage extends StatelessWidget {
  const ContractsPage({super.key, this.filter = const ContractFilter()});

  /// Bir şirkətin və ya təşkilatın müqavilələri üçün şərtlə açılır.
  final ContractFilter filter;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ContractsBloc>(param1: filter)..add(const IntelListRefreshed())),
        BlocProvider(create: (_) => sl<ContractPrefsBloc>()),
      ],
      child: const _ContractsView(),
    );
  }
}

extension on ContractsState {
  ContractPage? get contracts => page as ContractPage?;
}

class _ContractsView extends StatelessWidget {
  const _ContractsView();

  void _onPrefsChanged(BuildContext context, ContractPrefsState state) {
    final l10n = context.l10n;
    final (:change, :failure) = state.outcome!.value;
    if (failure != null) return context.showSnack(failure.localize(l10n), tone: SnackTone.error);
    switch (change) {
      case ContractPrefsChange.minAmount:
        context.read<ContractsBloc>().add(const IntelListRefreshed());
      case ContractPrefsChange.letterOn:
        context.showSnack(l10n.contractsLetterOn, tone: SnackTone.success);
      case ContractPrefsChange.letterOff:
        context.showSnack(l10n.contractsLetterOff, tone: SnackTone.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ContractsBloc>();
    return BlocListener<ContractPrefsBloc, ContractPrefsState>(
      listenWhen: (prev, curr) => curr.outcome != null && prev.outcome != curr.outcome,
      listener: _onPrefsChanged,
      child: IntelListScaffold<Contract, ContractFilter>(
        title: l10n.contractsTitle,
        searchHint: l10n.contractsSearchHint,
        activeCount: (f) => f.activeCount,
        editFilter: (f) => showContractFilterSheet(context, f, hasMine: bloc.state.contracts?.hasMine ?? false),
        resetFilter: (f) => ContractFilter(ending: f.ending),
        freeNote: (page) => (page as ContractPage).full
            ? l10n.contractsFreeNote(page.access.freeDays)
            : l10n.contractsEndingFreeNote,
        // Paketsiz hesabda "Tezliklə bitənlər" yalnız nümunədir: server şərtlərə baxmır.
        searchable: (state) => !state.filter.ending || (state.page?.access.paid ?? true),
        empty: (state) => switch (state.contracts) {
          final page? when !page.ready || !page.judged =>
            (icon: Icons.hourglass_empty_rounded, title: l10n.marketLoading, hint: null),
          _ => null,
        },
        tabs: (state) => SegmentedTabs(
          onHeader: true,
          selectedIndex: state.filter.ending ? 1 : 0,
          onChanged: (i) => (i == 1) == state.filter.ending
              ? null
              : bloc.add(IntelListFilterChanged(state.filter.withEnding(ending: i == 1))),
          items: [SegmentItem(l10n.contractsTabAll), SegmentItem(l10n.contractsTabEnding)],
        ),
        // Bölmə dəyişəndə köhnə cavab yenisi gələnə qədər qalır: onun rəqəmləri bu bölməyə aid deyil.
        summary: (state) => [
          if (state.contracts case final page? when page.ending == state.filter.ending)
            _Summary(filter: state.filter, page: page),
        ],
        itemBuilder: (contract) => ContractCard(
          key: ValueKey(contract.id),
          contract: contract,
          shownBuyerKey: bloc.state.filter.buyerKey,
          shownSupplierKey: bloc.state.filter.supplierKey,
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.filter, required this.page});

  final ContractFilter filter;
  final ContractPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ContractsBloc>();
    void show(ContractFilter filter) => bloc.add(IntelListFilterChanged(filter));
    final chips = filter.ending ? _reasons(l10n, show) : _kinds(l10n, show);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if ((filter.buyerKey ?? filter.supplierKey) case final key? when page.full) ...[
          CompanyCondition(name: filter.companyName ?? key, onRemove: () => show(filter.withoutCompany())),
          const SizedBox(height: 12),
        ],
        if (page.corrected case final text?) ...[
          Text(l10n.contractsCorrected(text), style: context.text.bodySmall),
          const SizedBox(height: 12),
        ],
        if (filter.ending)
          ..._ending(context)
        else if (page.total > 0 && page.sum != null) ...[
          KpiGrid(
            items: [
              Kpi(l10n.contractsTotal, Formatters.amount(page.total)),
              Kpi(l10n.sortTotal, l10n.compactMoney(page.sum!), note: l10n.contractsSumNote),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (chips.isNotEmpty) ChipRow(children: chips),
      ],
    );
  }

  List<Widget> _ending(BuildContext context) {
    final l10n = context.l10n;
    final min = page.minAmount;
    final letter = page.letter == null
        ? null
        : context.select((ContractPrefsBloc b) => b.state.letter) ?? page.letter;
    return [
      if (page.total > 0) ...[
        Text(
          l10n.contractsEndingFound(page.total, Formatters.amount(page.total)),
          style: context.text.titleSmall,
        ),
        const SizedBox(height: 2),
      ],
      Row(
        children: [
          Expanded(
            child: Text(
              min > 0
                  ? l10n.contractsEndingHint(page.endingDays, Formatters.money(min))
                  : l10n.contractsEndingHintAny(page.endingDays),
              style: context.text.bodySmall,
            ),
          ),
          if (page.access.paid) ...[
            const SizedBox(width: 10),
            AppLink(label: l10n.commonChange, onTap: () => _editMinAmount(context)),
          ],
        ],
      ),
      const SizedBox(height: 12),
      if (letter != null) ...[_LetterCard(enabled: letter), const SizedBox(height: 12)],
    ];
  }

  Future<void> _editMinAmount(BuildContext context) async {
    final prefs = context.read<ContractPrefsBloc>();
    final amount = await showMinAmountSheet(context, page.minAmount);
    if (amount != null && amount != page.minAmount) prefs.add(ContractMinAmountSaved(amount));
  }

  List<Widget> _kinds(AppLocalizations l10n, void Function(ContractFilter filter) show) {
    final without = (page.kinds[ContractKind.single] ?? 0) + (page.kinds[ContractKind.direct] ?? 0);
    return [
      if (without > 0 || filter.withoutTender)
        AppChip(
          label: l10n.contractWithout,
          count: without,
          style: AppChipStyle.soft,
          selected: filter.withoutTender,
          onTap: () => show(filter.copyWith(withoutTender: !filter.withoutTender, kind: () => null)),
        ),
      for (final MapEntry(key: kind, value: count) in page.kinds.entries)
        AppChip(
          label: kind.label(l10n),
          count: count,
          style: AppChipStyle.soft,
          selected: filter.kind == kind,
          onTap: () => show(filter.copyWith(kind: () => filter.kind == kind ? null : kind, withoutTender: false)),
        ),
    ];
  }

  List<Widget> _reasons(AppLocalizations l10n, void Function(ContractFilter filter) show) => [
        for (final MapEntry(key: reason, value: count) in page.reasons.entries)
          if (count > 0 || filter.reason == reason)
            AppChip(
              label: reason.label(l10n),
              count: count,
              style: AppChipStyle.soft,
              selected: filter.reason == reason,
              onTap: () => show(filter.copyWith(reason: () => filter.reason == reason ? null : reason)),
            ),
      ];
}

/// Bitən müqavilələr haqqında həftəlik məktub.
class _LetterCard extends StatelessWidget {
  const _LetterCard({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.contractsLetter, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(l10n.contractsLetterHint, style: context.text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: enabled,
            onChanged: (v) => context.read<ContractPrefsBloc>().add(ContractLetterToggled(enabled: v)),
          ),
        ],
      ),
    );
  }
}
