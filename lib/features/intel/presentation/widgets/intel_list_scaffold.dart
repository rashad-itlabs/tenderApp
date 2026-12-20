import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/status.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/filter_button.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/header_search_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../../domain/entities/intel.dart';
import '../bloc/list/intel_list_bloc.dart';
import 'intel_parts.dart';

typedef EmptyNote = ({IconData icon, String title, String? hint});

/// Keçmiş tenderlər, rəqiblər, sifarişçilər, planlar, müqavilələr və əlaqələrin ortaq quruluşu:
/// başlıqda axtarış, filtr və tablar, altında səhifələnən siyahı.
class IntelListScaffold<T, F extends IntelFilter<F>> extends StatefulWidget {
  const IntelListScaffold({
    super.key,
    required this.title,
    required this.searchHint,
    required this.tabs,
    required this.activeCount,
    required this.editFilter,
    required this.resetFilter,
    required this.summary,
    required this.itemBuilder,
    this.freeNote,
    this.searchable,
    this.filterable,
    this.empty,
    this.placeholder,
    this.wideTabs = false,
  });

  final String title;
  final String searchHint;

  /// `null` — bölmələr yoxdur.
  final Widget? Function(IntelListState<T, F> state) tabs;

  /// Filtr düyməsindəki rəqəm.
  final int Function(F filter) activeCount;

  /// Filtr pəncərəsi; bağlananda `null`.
  final Future<F?> Function(F filter) editFilter;
  final F Function(F filter) resetFilter;

  /// Siyahının üstündəki hissə.
  final List<Widget> Function(IntelListState<T, F> state) summary;
  final Widget Function(T item) itemBuilder;

  /// Paketsiz hesaba nəyin göstərildiyi; verilməyibsə, son günlərin nəticələri.
  final String Function(IntelPage<T> page)? freeNote;

  /// `false` — axtarış və filtr gizlədilir: server bu halda onlara baxmır.
  final bool Function(IntelListState<T, F> state)? searchable;

  /// `false` — axtarış qalır, filtr düyməsi gizlədilir.
  final bool Function(IntelListState<T, F> state)? filterable;

  /// Boş siyahının izahı; `null` — adi "heç nə tapılmadı".
  final EmptyNote? Function(IntelListState<T, F> state)? empty;

  /// Boş siyahıda izahın yerinə göstərilən; `null` — izah qalır.
  final Widget? Function(IntelListState<T, F> state)? placeholder;

  /// Bölmələr ekranın kənarına qədər sürüşür və kənar boşluğunu özləri qoyur.
  final bool wideTabs;

  @override
  State<IntelListScaffold<T, F>> createState() => _IntelListScaffoldState<T, F>();
}

class _IntelListScaffoldState<T, F extends IntelFilter<F>> extends State<IntelListScaffold<T, F>> {
  late final IntelListBloc<T, F> _bloc = context.read();
  late final _search = TextEditingController(text: _bloc.state.filter.query);
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 600) _bloc.add(IntelListNextPageRequested<F>());
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() {
    final completer = Completer<void>();
    _bloc.add(IntelListRefreshed<F>(completer: completer));
    return completer.future;
  }

  Future<void> _openFilter() async {
    final filter = await widget.editFilter(_bloc.state.filter);
    if (filter != null && mounted) _bloc.add(IntelListFilterChanged(filter));
  }

  void _reset() {
    _search.clear();
    _bloc.add(IntelListFilterChanged(widget.resetFilter(_bloc.state.filter)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<IntelListBloc<T, F>, IntelListState<T, F>>(
        builder: (context, state) => Column(
          children: [
            GradientHeader(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  HeaderAppBar(title: widget.title),
                  const SizedBox(height: 8),
                  if (widget.searchable?.call(state) ?? true) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
                      child: Row(
                        children: [
                          Expanded(
                            child: HeaderSearchField(
                              hint: widget.searchHint,
                              controller: _search,
                              onChanged: (q) => _bloc.add(IntelListQueryChanged<F>(q)),
                            ),
                          ),
                          if (widget.filterable?.call(state) ?? true) ...[
                            const SizedBox(width: 10),
                            FilterButton(count: widget.activeCount(state.filter), onTap: _openFilter),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (widget.tabs(state) case final tabs?)
                    widget.wideTabs
                        ? tabs
                        : Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page), child: tabs),
                ],
              ),
            ),
            AnimatedOpacity(
              opacity: state.status == LoadStatus.loading && state.items.isNotEmpty ? 1 : 0,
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
                  slivers: _slivers(state),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _slivers(IntelListState<T, F> state) {
    final l10n = context.l10n;
    final page = state.page;
    final empty = widget.empty?.call(state);
    if (state.items.isEmpty && state.status.isLoading) {
      return [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, 0),
          sliver: SliverList.separated(
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, _) => const Skeleton(height: 130, radius: AppRadius.card),
          ),
        ),
      ];
    }
    if (state.status == LoadStatus.failure) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: FailureView(failure: state.failure!, onRetry: () => _bloc.add(IntelListRefreshed<F>())),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, 14),
        sliver: SliverList.list(
          children: [
            if (page != null && !page.access.paid) ...[
              FreeNote(access: page.access, text: widget.freeNote?.call(page)),
              const SizedBox(height: 14),
            ],
            ...widget.summary(state),
          ],
        ),
      ),
      if (state.items.isEmpty)
        SliverToBoxAdapter(
          child: widget.placeholder?.call(state) ?? EmptyView(
            icon: empty?.icon ?? Icons.search_off_rounded,
            title: empty?.title ?? l10n.intelEmpty,
            subtitle: empty != null
                ? empty.hint
                : page != null && !page.ready
                    ? l10n.intelArchiveLoading
                    : l10n.emptyTendersHint,
            action: empty != null || state.filter == widget.resetFilter(state.filter)
                ? null
                : AppButton(
                    label: l10n.commonReset,
                    expand: false,
                    size: AppButtonSize.medium,
                    variant: AppButtonVariant.secondary,
                    onPressed: _reset,
                  ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          sliver: SliverList.separated(
            itemCount: state.items.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) => i < state.items.length
                ? widget.itemBuilder(state.items[i])
                : const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LoadingView()),
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: 40)),
    ];
  }
}

/// "Tapıldı: 124 şirkət".
class FoundLabel extends StatelessWidget {
  const FoundLabel({super.key, required this.count});

  final String count;

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(
          text: '${context.l10n.foundLabel} ',
          children: [
            TextSpan(text: count, style: TextStyle(color: context.palette.textPrimary, fontWeight: FontWeight.w800)),
          ],
        ),
        style: context.text.bodyMedium,
      );
}
