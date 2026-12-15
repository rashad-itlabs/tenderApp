import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/status.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/header_search_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../../domain/entities/tender_filter.dart';
import '../bloc/tender_list/tender_list_bloc.dart';
import '../tender_labels.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/sort_sheet.dart';
import '../widgets/tender_card.dart';

/// Canlı tenderlər. [TenderListBloc] alt menyu qabığında yaradılır ki,
/// ana səhifədən axtarış/kateqoriya keçidləri işləsin.
class TenderListPage extends StatefulWidget {
  const TenderListPage({super.key});

  @override
  State<TenderListPage> createState() => _TenderListPageState();
}

class _TenderListPageState extends State<TenderListPage> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();

  TenderListBloc get _bloc => context.read<TenderListBloc>();

  @override
  void initState() {
    super.initState();
    _bloc.add(const TenderListStarted());
    _scroll.addListener(_onScroll);
    _search.text = _bloc.state.filter.query;
    // Ana səhifədən gələn sorğu, səhifə hələ qurulmamışkən göndərilmiş ola bilər.
    final pending = _bloc.state.uiRequest;
    if (pending != null) WidgetsBinding.instance.addPostFrameCallback((_) => _handleUiRequest(pending.value));
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scroll.position.extentAfter < 500) _bloc.add(const TenderListNextPageRequested());
  }

  void _handleUiRequest(TenderListUiRequest request) {
    if (!mounted) return;
    switch (request) {
      case TenderListUiRequest.search:
        _searchFocus.requestFocus();
      case TenderListUiRequest.filters:
        _openFilters();
    }
  }

  Future<void> _openFilters() async {
    final result = await showTenderFilterSheet(context, _bloc.state.filter);
    if (result != null && mounted) _bloc.add(TenderListFiltersApplied(result));
  }

  Future<void> _openSort() async {
    final result = await showSortSheet(context, _bloc.state.filter.sort);
    if (result != null && mounted) _bloc.add(TenderListSortChanged(result));
  }

  Future<void> _refresh() {
    final completer = Completer<void>();
    _bloc.add(TenderListRefreshed(completer: completer));
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TenderListBloc, TenderListState>(
      listenWhen: (prev, curr) =>
          (curr.uiRequest != null && prev.uiRequest != curr.uiRequest) || prev.filter.query != curr.filter.query,
      listener: (context, state) {
        if (_search.text.trim() != state.filter.query) _search.text = state.filter.query;
        final request = state.uiRequest;
        if (request != null) _handleUiRequest(request.value);
      },
      child: Scaffold(
        body: BlocBuilder<TenderListBloc, TenderListState>(
          builder: (context, state) {
            return Column(
              children: [
                _Header(
                  state: state,
                  search: _search,
                  searchFocus: _searchFocus,
                  onFilters: _openFilters,
                  onSort: _openSort,
                ),
                AnimatedOpacity(
                  opacity: state.status == LoadStatus.loading && state.tenders.isNotEmpty ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const LinearProgressIndicator(minHeight: 2, backgroundColor: Colors.transparent),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: CustomScrollView(
                      controller: _scroll,
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 10, 8, 6),
                          sliver: SliverToBoxAdapter(child: _ResultBar(state: state, onSort: _openSort)),
                        ),
                        ..._body(context, state),
                        const SliverToBoxAdapter(child: SizedBox(height: 120)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, TenderListState state) {
    final l10n = context.l10n;
    if (state.tenders.isEmpty && state.status.isLoading) {
      return [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          sliver: SliverList.separated(
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, _) => const TenderCardSkeleton(),
          ),
        ),
      ];
    }
    if (state.tenders.isEmpty && state.status == LoadStatus.failure) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: FailureView(failure: state.failure!, onRetry: _refresh),
        ),
      ];
    }
    if (state.tenders.isEmpty) {
      final hasFilters = state.filter.activeCount > 0 || state.filter.query.isNotEmpty || state.filter.quick != QuickFilter.all;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyView(
            icon: Icons.search_off_rounded,
            title: l10n.emptyTenders,
            subtitle: l10n.emptyTendersHint,
            action: hasFilters
                ? AppButton(
                    label: l10n.commonReset,
                    expand: false,
                    size: AppButtonSize.medium,
                    variant: AppButtonVariant.secondary,
                    onPressed: () {
                      _search.clear();
                      _bloc.add(const TenderListFiltersApplied(TenderFilter()));
                    },
                  )
                : null,
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        sliver: SliverList.separated(
          itemCount: state.tenders.length + (state.hasMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, i) {
            if (i >= state.tenders.length) {
              return const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LoadingView());
            }
            return TenderCard(tender: state.tenders[i]);
          },
        ),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.state,
    required this.search,
    required this.searchFocus,
    required this.onFilters,
    required this.onSort,
  });

  final TenderListState state;
  final TextEditingController search;
  final FocusNode searchFocus;
  final VoidCallback onFilters;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<TenderListBloc>();
    final synced = state.lastSyncedAt;
    final minutes = synced == null ? null : DateTime.now().difference(synced).inMinutes.clamp(0, 999);

    return GradientHeader(
      padding: const EdgeInsets.only(top: 8, bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, 0, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.liveTenders, style: context.text.headlineMedium?.copyWith(color: AppPalette.onHeader)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const LiveDot(size: 7),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              minutes == null ? l10n.liveIntegration : l10n.syncedAgo(minutes),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, color: AppPalette.onHeaderMuted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                GlassIconButton(icon: Icons.swap_vert_rounded, size: 46, tooltip: l10n.sortTitle, onTap: onSort),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: search,
                    builder: (context, value, _) => HeaderSearchField(
                      hint: l10n.tenderSearchHint,
                      controller: search,
                      focusNode: searchFocus,
                      onChanged: (q) => bloc.add(TenderListQueryChanged(q)),
                      trailing: value.text.isEmpty
                          ? null
                          : IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.close_rounded, color: context.palette.textMuted, size: 20),
                              onPressed: () {
                                search.clear();
                                bloc.add(const TenderListQueryChanged(''));
                              },
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _FilterButton(count: state.filter.activeCount, onTap: onFilters),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              itemCount: QuickFilter.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final q = QuickFilter.values[i];
                return AppChip(
                  label: q.label(l10n),
                  style: AppChipStyle.glass,
                  selected: state.filter.quick == q,
                  dotColor: switch (q) {
                    QuickFilter.active => AppColors.emerald400,
                    QuickFilter.last3 => AppColors.amber400,
                    _ => null,
                  },
                  onTap: () => bloc.add(TenderListQuickFilterChanged(q)),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: AppColors.red500,
      offset: const Offset(-2, 2),
      child: Material(
        color: p.surface,
        borderRadius: AppRadius.inputAll,
        child: InkWell(
          borderRadius: AppRadius.inputAll,
          onTap: onTap,
          child: SizedBox(
            width: 50,
            height: 50,
            child: Icon(Icons.tune_rounded, color: p.primary),
          ),
        ),
      ),
    );
  }
}

class _ResultBar extends StatelessWidget {
  const _ResultBar({required this.state, required this.onSort});

  final TenderListState state;
  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: '${l10n.foundLabel} ',
              style: TextStyle(color: p.textSecondary, fontSize: 14),
              children: [
                TextSpan(
                  text: l10n.tenderCount(state.total),
                  style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
        TextButton.icon(
          onPressed: onSort,
          iconAlignment: IconAlignment.end,
          icon: Icon(Icons.expand_more_rounded, color: p.textPrimary, size: 20),
          label: Text(
            state.filter.sort.label(l10n),
            style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
