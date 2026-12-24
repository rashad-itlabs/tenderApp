import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../subscription/presentation/plan_labels.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../bloc/categories_bloc.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CategoriesBloc>()..add(const CategoriesStarted()),
      child: MultiBlocListener(
        listeners: [
          BlocListener<CategoriesBloc, CategoriesState>(
            listenWhen: (prev, curr) => curr.message != null && prev.message != curr.message,
            listener: (context, state) {
              final l10n = context.l10n;
              switch (state.message!.value) {
                case CategoriesMessage.limitReached:
                  context.showSnack(l10n.categoryLimitReached);
                case CategoriesMessage.saved:
                  context.showSnack(l10n.categoriesSaved, tone: SnackTone.success);
                  if (context.canPop()) context.pop();
              }
            },
          ),
          BlocListener<CategoriesBloc, CategoriesState>(
            listenWhen: (prev, curr) => curr.actionFailure != null && prev.actionFailure != curr.actionFailure,
            listener: (context, state) =>
                context.showSnack(state.actionFailure!.value.localize(context.l10n), tone: SnackTone.error),
          ),
        ],
        child: const _CategoriesView(),
      ),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<CategoriesBloc, CategoriesState>(
      builder: (context, state) {
        final bloc = context.read<CategoriesBloc>();
        return Scaffold(
          extendBody: true,
          body: Column(
            children: [
              GradientHeader(
                padding: const EdgeInsets.only(bottom: 14),
                child: HeaderAppBar(title: l10n.watchedCategories),
              ),
              Expanded(
                child: switch (state.status) {
                  LoadStatus.initial || LoadStatus.loading => const LoadingView(),
                  LoadStatus.failure => LoadErrorView(
                      failure: state.failure!,
                      onRetry: () => bloc.add(const CategoriesStarted()),
                    ),
                  LoadStatus.success => ListView(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 18, AppSpacing.page, 120),
                      children: [
                        _PlanLimitCard(state: state),
                        SectionHeader(
                          title: l10n.categoriesTitle,
                          action: state.isUnlimited ? null : l10n.unlimitedChoice,
                          onAction: () => context.push(AppRoutes.pricing),
                        ),
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (var i = 0; i < state.categories.length; i++) ...[
                                if (i > 0) Divider(color: context.palette.divider, height: 1),
                                _CategoryRow(
                                  index: i,
                                  selected: state.selected.contains(state.categories[i].code),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                },
              ),
            ],
          ),
          bottomNavigationBar: state.status == LoadStatus.success
              ? BottomActionBar(
                  child: AppButton(
                    label: l10n.saveCategories(state.selected.length),
                    leading: Icons.check_rounded,
                    loading: state.saveStatus.isSubmitting,
                    onPressed: state.hasChanges ? () => bloc.add(const CategoriesSaved()) : null,
                  ),
                )
              : null,
        );
      },
    );
  }
}

class _PlanLimitCard extends StatelessWidget {
  const _PlanLimitCard({required this.state});

  final CategoriesState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final sub = state.subscription;
    final limit = state.limit;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBox(
            icon: sub == null ? Icons.workspace_premium_outlined : Icons.workspace_premium_rounded,
            tone: sub == null ? IconTone.warning : IconTone.primary,
            size: 46,
            iconSize: 24,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sub == null ? l10n.noSubscription : l10n.planPackage(sub.plan.code.fullName(l10n)),
                        style: context.text.titleSmall,
                      ),
                    ),
                    Text(
                      limit == null ? '${state.selected.length} / ∞' : '${state.selected.length} / $limit',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: p.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  limit == null ? l10n.unlimitedCategoriesHint : l10n.planCategoryLimit(limit),
                  style: context.text.bodySmall,
                ),
                if (limit != null) ...[
                  const SizedBox(height: 10),
                  AppProgressBar(value: state.selected.length / limit),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.index, required this.selected});

  final int index;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final category = context.read<CategoriesBloc>().state.categories[index];
    return InkWell(
      onTap: () => context.read<CategoriesBloc>().add(CategoryToggled(category.code)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
        child: Row(
          children: [
            IconBox(icon: category.code.icon, tone: selected ? IconTone.primary : IconTone.muted, size: 46, iconSize: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.code.label(l10n), style: context.text.titleSmall),
                  const SizedBox(height: 2),
                  Text(l10n.tenderCount(category.tenderCount), style: context.text.bodySmall),
                ],
              ),
            ),
            AppCheckbox(value: selected, size: 26),
          ],
        ),
      ),
    );
  }
}
