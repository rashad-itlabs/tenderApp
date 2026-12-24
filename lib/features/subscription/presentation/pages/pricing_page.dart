import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/segmented_tabs.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/widgets/auth_header.dart';
import '../../domain/entities/subscription_plan.dart';
import '../bloc/pricing/pricing_bloc.dart';
import '../payment_args.dart';
import '../widgets/note_box.dart';
import '../widgets/plan_card.dart';

class PricingPage extends StatelessWidget {
  const PricingPage({super.key, this.fromRegistration = false});

  /// Qeydiyyatın 3-cü addımı kimi açılıb.
  final bool fromRegistration;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PricingBloc>()..add(const PricingStarted()),
      child: _PricingView(fromRegistration: fromRegistration),
    );
  }
}

class _PricingView extends StatelessWidget {
  const _PricingView({required this.fromRegistration});

  final bool fromRegistration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    return Scaffold(
      body: Column(
        children: [
          if (fromRegistration)
            _RegistrationHeader(onSkip: () => context.go(AppRoutes.home))
          else
            GradientHeader(
              padding: const EdgeInsets.only(bottom: 14),
              child: HeaderAppBar(title: l10n.pricingTitle),
            ),
          Expanded(
            child: BlocBuilder<PricingBloc, PricingState>(
              builder: (context, state) {
                final bloc = context.read<PricingBloc>();
                return switch (state.status) {
                  LoadStatus.initial || LoadStatus.loading => const LoadingView(),
                  LoadStatus.failure => ErrorView(
                      message: state.failure!.localize(l10n),
                      onRetry: () => bloc.add(const PricingStarted()),
                    ),
                  // Komanda üzvünün paketi rəhbərindir: paketlər göstərilmir.
                  LoadStatus.success when state.terms.teamMember => EmptyView(
                      icon: Icons.groups_rounded,
                      title: l10n.teamPlan,
                    ),
                  LoadStatus.success => ListView(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 20, AppSpacing.page, 40),
                      children: [
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: p.primarySoft,
                              borderRadius: AppRadius.pillAll,
                              border: Border.all(color: p.primarySoftBorder),
                            ),
                            child: Text(
                              context.upper(l10n.pricingEyebrow),
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1, color: p.primaryStrong),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(l10n.pricingHeadline, textAlign: TextAlign.center, style: context.text.headlineSmall),
                        const SizedBox(height: 8),
                        Text(
                          l10n.pricingNote,
                          textAlign: TextAlign.center,
                          style: context.text.bodyMedium?.copyWith(color: p.textSecondary, height: 1.45),
                        ),
                        if (state.trialKept) ...[
                          const SizedBox(height: 14),
                          NoteBox(text: l10n.trialKept, icon: Icons.event_available_rounded, positive: true),
                        ],
                        const SizedBox(height: 16),
                        SegmentedTabs(
                          selectedIndex: state.period.index,
                          onChanged: (i) => bloc.add(PricingPeriodChanged(BillingPeriod.values[i])),
                          items: [
                            SegmentItem(l10n.billingMonthly),
                            SegmentItem(l10n.billingYearly),
                          ],
                        ),
                        const SizedBox(height: 18),
                        for (final plan in state.plans)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: PlanCard(
                              plan: plan,
                              period: state.period,
                              selected: state.selected == plan.code,
                              isCurrent: state.isCurrent(plan.code),
                              onSelect: () => bloc.add(PricingPlanSelected(plan.code)),
                              onSubscribe: () => context.push(
                                AppRoutes.payment,
                                extra: PaymentArgs(plan: plan.code, period: state.period, fromRegistration: fromRegistration),
                              ),
                            ),
                          ),
                        const _InEveryPlan(),
                        if (state.isTrial) ...[
                          const SizedBox(height: 14),
                          NoteBox(text: l10n.trialLimits),
                        ],
                      ],
                    ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RegistrationHeader extends StatelessWidget {
  const _RegistrationHeader({required this.onSkip});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RegistrationStepsHeader(
      title: l10n.pricingTitle,
      step: 2,
      labels: [l10n.stepInfo, l10n.stepVerify, l10n.stepReview],
      onBack: onSkip,
      action: TextButton(
        onPressed: onSkip,
        style: TextButton.styleFrom(foregroundColor: AppPalette.onHeader),
        child: Text(l10n.commonSkip),
      ),
    );
  }
}

/// Hər üç paketdə olanlar: kartlarda təkrarlanmır.
class _InEveryPlan extends StatelessWidget {
  const _InEveryPlan();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconBox(icon: Icons.done_all_rounded, tone: IconTone.success, size: 36, iconSize: 19),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.planEvery, style: context.text.titleSmall),
                const SizedBox(height: 4),
                Text(l10n.planEveryBody, style: context.text.bodySmall?.copyWith(height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
