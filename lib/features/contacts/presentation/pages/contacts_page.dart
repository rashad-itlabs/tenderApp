import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/result/result.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../categories/domain/repositories/category_repository.dart';
import '../../../intel/presentation/widgets/intel_list_scaffold.dart';
import '../../../intel/presentation/widgets/intel_parts.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../../domain/entities/contacts_directory.dart';
import '../bloc/contacts_blocs.dart';
import '../bloc/opens/contact_opens_bloc.dart';
import '../contacts_labels.dart';
import '../widgets/contact_row_card.dart';
import '../widgets/contact_sheet.dart';
import '../widgets/contacts_filter_sheet.dart';
import '../widgets/contacts_teaser.dart';

/// Əlaqələr: dövlət təşkilatlarında satınalmaya cavabdeh şəxslər.
class ContactsDirectoryPage extends StatelessWidget {
  const ContactsDirectoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ContactsBloc>(param1: const ContactsFilter())..add(const IntelListRefreshed())),
        BlocProvider(create: (_) => sl<ContactOpensBloc>()),
      ],
      child: const _ContactsView(),
    );
  }
}

extension on ContactsState {
  ContactsPage? get contacts => page as ContactsPage?;

  bool get unpaid => page?.access.paid == false;
}

class _ContactsView extends StatefulWidget {
  const _ContactsView();

  @override
  State<_ContactsView> createState() => _ContactsViewState();
}

class _ContactsViewState extends State<_ContactsView> {
  /// Profildə kateqoriya seçilib: siyahının öz cavabında bu yoxdur.
  bool _hasMine = false;

  /// Pulsuz günlər: paket açıqdır, "Əlaqələr" isə bağlı. "Paket lazımdır" yazılmır.
  bool _trial = false;

  @override
  void initState() {
    super.initState();
    _checkMine();
    _checkTrial();
  }

  Future<void> _checkMine() async {
    if (await sl<CategoryRepository>().getWatched() case Ok(:final value)) _hasMine = value.codes.isNotEmpty;
  }

  Future<void> _checkTrial() async {
    final current = await sl<SubscriptionRepository>().getCurrent();
    if (current case Ok(value: final sub?) when sub.isTrial && mounted) setState(() => _trial = true);
  }

  static EmptyNote? _empty(AppLocalizations l10n, ContactsState state) {
    if (state.page?.ready == false) return (icon: Icons.hourglass_empty_rounded, title: l10n.marketLoading, hint: null);
    if (state.filter.view != ContactsView.opened) return null;
    return (icon: Icons.contact_phone_outlined, title: l10n.contactsOpenedEmpty, hint: null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ContactsBloc>();
    return BlocListener<ContactsBloc, ContactsState>(
      listenWhen: (prev, curr) => curr.page != null && prev.page != curr.page,
      listener: (context, state) => context.read<ContactOpensBloc>().add(ContactOpensCounted(state.contacts!.used)),
      child: IntelListScaffold<ContactRow, ContactsFilter>(
        title: l10n.contactsSection,
        searchHint: l10n.buyerSearchHint,
        activeCount: (f) => f.activeCount,
        editFilter: (f) => showContactsFilterSheet(context, f, hasMine: _hasMine),
        resetFilter: (f) => ContactsFilter(view: f.view),
        freeNote: (page) {
          final refusal = (page as ContactsPage).refusal;
          if (refusal != null) return ['${refusal.message}.', ?refusal.note].join(' ');
          return _trial ? l10n.lockedTrialBody : l10n.lockedBody;
        },
        searchable: (state) => !state.unpaid && state.filter.view != ContactsView.opened,
        filterable: (state) => state.filter.view != ContactsView.between,
        empty: (state) => _empty(l10n, state),
        placeholder: (state) => state.unpaid && state.page!.ready ? const ContactsTeaser() : null,
        wideTabs: true,
        tabs: (state) => state.unpaid ? null : _ViewTabs(view: state.filter.view, facts: state.contacts?.facts),
        // Bölmə dəyişəndə köhnə cavab yenisi gələnə qədər qalır: onun rəqəmləri bu bölməyə aid deyil.
        summary: (state) => [
          if (state.contacts case final page? when page.ready)
            if (state.unpaid)
              _Totals(page: page)
            else if (page.view == state.filter.view)
              _Summary(filter: state.filter, page: page),
        ],
        itemBuilder: (row) => BlocSelector<ContactOpensBloc, ContactOpensState, bool>(
          key: ValueKey((row.runtimeType, row is PersonRow ? row.id : row.openKey)),
          selector: (opens) => opens.isOpened(row),
          builder: (context, opened) => ContactRowCard(
            row: row,
            opened: opened,
            onOpen: () => showContactSheet(context, row, limit: bloc.state.contacts?.limit),
          ),
        ),
      ),
    );
  }
}

class _ViewTabs extends StatelessWidget {
  const _ViewTabs({required this.view, required this.facts});

  final ContactsView view;

  /// Cavab gələnə qədər `null`.
  final ContactsFacts? facts;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ContactsBloc>();
    final used = context.select((ContactOpensBloc b) => b.state.used);
    return ChipRow(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      children: [
        for (final v in ContactsView.values)
          AppChip(
            label: v.label(context.l10n),
            style: AppChipStyle.glass,
            selected: v == view,
            count: switch (v) {
              ContactsView.organisations => null,
              ContactsView.people => facts?.people,
              ContactsView.between => facts?.between,
              ContactsView.opened => used == 0 ? null : used,
            },
            onTap: () => v == view ? null : bloc.add(IntelListFilterChanged(bloc.state.filter.withView(v))),
          ),
      ],
    );
  }
}

/// Siyahının üstü: bir toxunuşla daraldan şərt, say və günlük limit.
class _Summary extends StatelessWidget {
  const _Summary({required this.filter, required this.page});

  final ContactsFilter filter;
  final ContactsPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<ContactsBloc>();
    final used = context.select((ContactOpensBloc b) => b.state.used);
    void show(ContactsFilter filter) => bloc.add(IntelListFilterChanged(filter));
    final withOpen = filter.activity == ContactsActivity.open;
    final chip = switch (filter.view) {
      ContactsView.organisations => AppChip(
          label: l10n.contactsWithOpen,
          count: page.facts.withOpenTender,
          style: AppChipStyle.soft,
          selected: withOpen,
          onTap: () => show(filter.copyWith(activity: () => withOpen ? null : ContactsActivity.open)),
        ),
      ContactsView.people => AppChip(
          label: l10n.contactsNew,
          count: page.facts.newPeople,
          style: AppChipStyle.soft,
          selected: filter.onlyNew,
          onTap: () => show(filter.copyWith(onlyNew: !filter.onlyNew)),
        ),
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (chip != null) ...[chip, const SizedBox(height: 12)],
        if (filter.view == ContactsView.between) ...[
          Text(l10n.contactsBetweenHint, style: context.text.bodySmall),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (page.total > 0) Text(filter.view.count(l10n, page.total), style: context.text.titleSmall),
            Text(l10n.usedToday(used, page.limit), style: context.text.bodySmall),
          ],
        ),
      ],
    );
  }
}

/// Paketsiz hesaba yalnız ümumi rəqəmlər göstərilir.
class _Totals extends StatelessWidget {
  const _Totals({required this.page});

  final ContactsPage page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return KpiGrid(
      items: [
        Kpi(l10n.contactsTabOrganisations, Formatters.amount(page.total)),
        Kpi(l10n.contactsWithOpen, Formatters.amount(page.facts.withOpenTender)),
        Kpi(l10n.contactsTabPeople, Formatters.amount(page.facts.people)),
        Kpi(l10n.contactsNew, Formatters.amount(page.facts.newPeople)),
      ],
    );
  }
}
