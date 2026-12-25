import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/header_search_field.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/pinned_header_bar.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/bloc/auth/auth_bloc.dart';
import '../../../intel/presentation/bloc/availability/intel_availability_bloc.dart';
import '../../../notifications/presentation/bloc/notifications_bloc.dart';
import '../../../subscription/domain/entities/subscription.dart';
import '../../../subscription/domain/entities/subscription_plan.dart';
import '../../../subscription/presentation/plan_labels.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../../../tenders/presentation/bloc/tender_list/tender_list_bloc.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../../tenders/presentation/widgets/tender_card.dart';
import '../bloc/home_bloc.dart';
import '../widgets/user_avatar.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HomeBloc>()..add(const HomeStarted()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _refresh(BuildContext context) {
    final completer = Completer<void>();
    context.read<HomeBloc>().add(HomeRefreshed(completer: completer));
    return completer.future;
  }

  void _openTenders(BuildContext context, TenderListUiRequest request) {
    context.read<TenderListBloc>().add(TenderListUiRequested(request));
    context.go(AppRoutes.tenders);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return PinnedHeaderBar(
            title: l10n.navHome,
            actions: const [_NotificationsButton(size: 40)],
            child: RefreshIndicator(
              onRefresh: () => _refresh(context),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: GradientHeader(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 12, AppSpacing.page, 22),
                      child: Column(
                        children: [
                          const _Greeting(),
                          const SizedBox(height: 18),
                          HeaderSearchField(
                            hint: l10n.searchHint,
                            readOnly: true,
                            onTap: () => _openTenders(context, TenderListUiRequest.search),
                            trailing: IconButton(
                              tooltip: l10n.filtersTitle,
                              onPressed: () => _openTenders(context, TenderListUiRequest.filters),
                              icon: Icon(Icons.tune_rounded, color: context.palette.primary),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _GlassStat(value: _n(state.stats?.active), label: l10n.statActive, color: AppColors.white),
                              const SizedBox(width: 10),
                              _GlassStat(
                                value: state.stats == null ? '—' : '+${state.stats!.newToday}',
                                label: l10n.statNewToday,
                                color: AppColors.emerald300,
                              ),
                              const SizedBox(width: 10),
                              _GlassStat(value: _n(state.stats?.urgent), label: l10n.statUrgent, color: AppColors.amber300),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.status == LoadStatus.failure && !state.hasData)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: ErrorView(
                        message: state.failure!.localize(l10n),
                        onRetry: () => context.read<HomeBloc>().add(const HomeStarted()),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 18, AppSpacing.page, 120),
                      sliver: SliverList.list(
                        children: [
                          if (!state.hasData)
                            const AppCard(child: SizedBox(height: 44))
                          else
                            _SubscriptionCard(subscription: state.subscription, teamMember: state.terms.teamMember),
                          SectionHeader(
                            title: l10n.myCategories,
                            action: l10n.commonEdit,
                            onAction: () => context.push(AppRoutes.categories),
                          ),
                          _WatchedCategories(state: state),
                          SectionHeader(
                            title: l10n.recommendedTenders,
                            action: l10n.commonAll,
                            onAction: () => context.go(AppRoutes.tenders),
                          ),
                          ..._tenders(context, state),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static String _n(int? v) => v == null ? '—' : '$v';

  List<Widget> _tenders(BuildContext context, HomeState state) {
    if (!state.hasData) {
      return [for (var i = 0; i < 2; i++) const Padding(padding: EdgeInsets.only(bottom: 14), child: TenderCardSkeleton())];
    }
    if (state.tendersLocked) return const [LockedView()];
    if (state.tenders.isEmpty && state.status == LoadStatus.failure) {
      return [
        ErrorView(
          message: state.failure!.localize(context.l10n),
          onRetry: () => context.read<HomeBloc>().add(const HomeStarted()),
        ),
      ];
    }
    if (state.tenders.isEmpty) {
      return [EmptyView(icon: Icons.inbox_outlined, title: context.l10n.emptyTenders, subtitle: context.l10n.emptyTendersHint)];
    }
    return [
      for (final t in state.tenders) Padding(padding: const EdgeInsets.only(bottom: 14), child: TenderCard(tender: t)),
    ];
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthBloc b) => b.state.user);
    return Row(
      children: [
        UserAvatar(initials: user?.initials ?? '', size: 50),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.welcomeBack, style: const TextStyle(fontSize: 14, color: AppPalette.onHeaderMuted)),
              const SizedBox(height: 2),
              Text(
                user?.fullName ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: -.3),
              ),
            ],
          ),
        ),
        const _NotificationsButton(size: 46),
      ],
    );
  }
}

class _NotificationsButton extends StatelessWidget {
  const _NotificationsButton({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final unread = context.select((NotificationsBloc b) => b.state.unreadCount);
    return GlassIconButton(
      icon: Icons.notifications_none_rounded,
      size: size,
      showDot: unread > 0,
      tooltip: context.l10n.navNotifications,
      // Bildirişlər alt menyudadırsa, ora keçilir, yoxdursa, üstə açılır.
      onTap: () => context.read<IntelAvailabilityBloc>().state.enabled
          ? context.push(AppRoutes.notifications)
          : context.go(AppRoutes.notificationsTab),
    );
  }
}

class _GlassStat extends StatelessWidget {
  const _GlassStat({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(13, 12, 10, 12),
        decoration: BoxDecoration(
          color: AppPalette.glass,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppPalette.glassBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: color, letterSpacing: -.4)),
            const SizedBox(height: 2),
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: AppPalette.onHeaderMuted)),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.subscription, this.teamMember = false});

  final Subscription? subscription;

  /// Paketi komandanın rəhbəri idarə edir: seçmə düyməsi yoxdur.
  final bool teamMember;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sub = subscription;
    if (teamMember) {
      return AppCard(
        child: Row(
          children: [
            const IconBox(icon: Icons.groups_rounded, size: 46, iconSize: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.planPackage((sub?.plan.code ?? PlanCode.enterprise).fullName(l10n)),
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(l10n.teamPlan, style: context.text.bodySmall),
                ],
              ),
            ),
          ],
        ),
      );
    }
    if (sub != null && sub.isTrial) return _TrialCard(subscription: sub);
    if (sub == null) {
      return AppCard(
        child: Row(
          children: [
            const IconBox(icon: Icons.workspace_premium_outlined, tone: IconTone.warning, size: 46, iconSize: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.noSubscription, style: context.text.titleSmall),
                  const SizedBox(height: 2),
                  Text(l10n.noSubscriptionHint, style: context.text.bodySmall),
                ],
              ),
            ),
            AppButton(
              label: l10n.choosePlan,
              size: AppButtonSize.medium,
              expand: false,
              onPressed: () => context.push(AppRoutes.pricing),
            ),
          ],
        ),
      );
    }
    final now = DateTime.now();
    return AppCard(
      onTap: () => context.push(AppRoutes.pricing),
      child: Row(
        children: [
          const IconBox(icon: Icons.workspace_premium_rounded, size: 46, iconSize: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.planPackage(sub.plan.code.fullName(l10n)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(l10n.daysLeft(sub.daysLeft(now)), style: context.text.bodySmall),
                  ],
                ),
                const SizedBox(height: 10),
                AppProgressBar(value: sub.progress(now)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, color: context.palette.textMuted),
        ],
      ),
    );
  }
}

/// Pulsuz günlər: paketin adı və qiyməti yox, son gün və paket seçmə düyməsi.
class _TrialCard extends StatelessWidget {
  const _TrialCard({required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sub = subscription;
    final now = DateTime.now();
    return AppCard(
      onTap: () => context.push(AppRoutes.pricing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const IconBox(icon: Icons.card_giftcard_rounded, tone: IconTone.success, size: 46, iconSize: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.trialTitle, style: context.text.titleSmall),
                    const SizedBox(height: 2),
                    Text(l10n.trialUntil(Formatters.date(sub.expiresAt)), style: context.text.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(l10n.daysLeft(sub.daysLeft(now)), style: context.text.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          AppProgressBar(value: sub.progress(now)),
          const SizedBox(height: 14),
          AppButton(
            label: l10n.trialButton,
            size: AppButtonSize.medium,
            onPressed: () => context.push(AppRoutes.pricing),
          ),
        ],
      ),
    );
  }
}

class _WatchedCategories extends StatelessWidget {
  const _WatchedCategories({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!state.hasData) {
      return const ChipRow(children: [Skeleton(width: 160, height: 36, radius: AppRadius.pill), Skeleton(width: 140, height: 36, radius: AppRadius.pill)]);
    }
    if (state.watched.isEmpty) {
      return AppCard(
        onTap: () => context.push(AppRoutes.categories),
        child: Row(
          children: [
            const IconBox(icon: Icons.add_rounded),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.noCategoriesYet, style: context.text.bodyMedium)),
            Text(l10n.addCategories, style: TextStyle(fontWeight: FontWeight.w700, color: context.palette.primary)),
          ],
        ),
      );
    }
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: state.watched.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = state.watched[i];
          return AppChip(
            label: c.code.label(l10n),
            icon: c.code.icon,
            count: c.tenderCount,
            selected: i == 0,
            onTap: () {
              context.read<TenderListBloc>().add(TenderListCategoryOpened(c.code));
              context.go(AppRoutes.tenders);
            },
          );
        },
      ),
    );
  }
}
