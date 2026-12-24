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
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/widgets/auth_header.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../domain/entities/payment.dart';
import '../../domain/entities/plan_terms.dart';
import '../bloc/payment/payment_bloc.dart';
import '../payment_args.dart';
import '../plan_labels.dart';
import '../widgets/locked_view.dart';
import '../widgets/note_box.dart';

class PaymentPage extends StatelessWidget {
  const PaymentPage({super.key, required this.args});

  final PaymentArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PaymentBloc>(param1: args)..add(const PaymentStarted()),
      child: MultiBlocListener(
        listeners: [
          BlocListener<PaymentBloc, PaymentState>(
            listenWhen: (prev, curr) => curr.actionFailure != null && prev.actionFailure != curr.actionFailure,
            listener: (context, state) =>
                context.showSnack(state.actionFailure!.value.localize(context.l10n), tone: SnackTone.error),
          ),
          BlocListener<PaymentBloc, PaymentState>(
            listenWhen: (prev, curr) => curr.order != null && prev.order != curr.order,
            listener: (context, state) async {
              final bloc = context.read<PaymentBloc>();
              final result = await context.push<CheckoutResult>(AppRoutes.checkout, extra: state.order!.value);
              if (!bloc.isClosed) bloc.add(PaymentCheckoutClosed(result ?? CheckoutResult.dismissed));
            },
          ),
          BlocListener<PaymentBloc, PaymentState>(
            listenWhen: (prev, curr) => curr.outcome != null && prev.outcome != curr.outcome,
            listener: (context, state) {
              final l10n = context.l10n;
              switch (state.outcome!) {
                case PaymentOutcome.paid:
                  context.showSnack(l10n.paymentSuccess, tone: SnackTone.success);
                case PaymentOutcome.pending:
                  context.showSnack(l10n.paymentPending);
              }
              context.go(args.fromRegistration ? AppRoutes.home : AppRoutes.profile);
            },
          ),
        ],
        child: _PaymentView(args: args),
      ),
    );
  }
}

class _PaymentView extends StatelessWidget {
  const _PaymentView({required this.args});

  final PaymentArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PaymentBloc, PaymentState>(
      builder: (context, state) {
        final bloc = context.read<PaymentBloc>();
        return Scaffold(
          extendBody: true,
          body: Column(
            children: [
              if (args.fromRegistration)
                RegistrationStepsHeader(
                  title: l10n.paymentTitle,
                  step: 2,
                  labels: [l10n.stepInfo, l10n.stepVerify, l10n.stepReview],
                )
              else
                GradientHeader(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: HeaderAppBar(title: l10n.paymentTitle),
                ),
              Expanded(
                child: switch (state.status) {
                  LoadStatus.initial || LoadStatus.loading => const LoadingView(),
                  LoadStatus.failure => LoadErrorView(
                      failure: state.failure!,
                      onRetry: () => bloc.add(const PaymentStarted()),
                    ),
                  LoadStatus.success => ListView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      // Alt zolaqda düymə və iki qeyd var: son sətirlər onun altında qalmasın.
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 20, AppSpacing.page, 190),
                      children: [
                        _Summary(state: state),
                        const SizedBox(height: 12),
                        _EndNote(state: state),
                        SectionHeader(title: l10n.paymentMethod),
                        for (final method in PaymentMethod.values)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _MethodCard(
                              selected: state.method == method,
                              title: method.label(l10n),
                              subtitle: method.hint(l10n),
                              trailing: method == PaymentMethod.bankCard
                                  ? const _CardBrands()
                                  : Icon(method.icon, color: context.palette.textMuted),
                              onTap: () => bloc.add(PaymentMethodChanged(method)),
                            ),
                          ),
                        const SizedBox(height: 8),
                        _Totals(amount: state.amount),
                      ],
                    ),
                },
              ),
            ],
          ),
          bottomNavigationBar: state.status == LoadStatus.success
              ? BottomActionBar(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (state.needsCategories)
                        AppButton(
                          label: l10n.addCategories,
                          leading: Icons.category_rounded,
                          onPressed: () => context.push(AppRoutes.categories),
                        )
                      else
                        AppButton(
                          label: l10n.payButton(Formatters.amount2(state.amount)),
                          leading: Icons.lock_rounded,
                          loading: state.submitStatus.isSubmitting,
                          onPressed: () => bloc.add(const PaymentSubmitted()),
                        ),
                      const SizedBox(height: 8),
                      if (!state.needsCategories) ...[
                        Text(
                          l10n.payOnce,
                          textAlign: TextAlign.center,
                          style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                      ],
                      Text(state.needsCategories ? l10n.noCategoriesYet : l10n.secure3d, textAlign: TextAlign.center, style: context.text.bodySmall),
                    ],
                  ),
                )
              : null,
        );
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.state});

  final PaymentState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plan = state.plan!;
    final from = DateTime.now();
    final to = state.endsAt(from);
    final categories = state.watched.isEmpty ? '—' : state.watched.map((c) => c.shortLabel(l10n)).join(', ');

    Widget row(String label, String value, {bool link = false}) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            children: [
              Text(label, style: context.text.bodyMedium),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
              ),
              if (link) Icon(Icons.chevron_right_rounded, size: 20, color: context.palette.textMuted),
            ],
          ),
        );

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              const IconBox(icon: Icons.workspace_premium_rounded, size: 46, iconSize: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${plan.code.fullName(l10n)} · ${state.period.label(l10n)}', style: context.text.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      l10n.paymentPeriodRange(Formatters.date(from), Formatters.date(to)),
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              AppLink(label: l10n.commonChange, fontSize: 14, onTap: () => context.pop()),
            ],
          ),
          const SizedBox(height: 6),
          Divider(color: context.palette.divider),
          InkWell(
            borderRadius: AppRadius.tileAll,
            onTap: () => context.push(AppRoutes.categories),
            child: row(l10n.summaryCategories, categories, link: true),
          ),
          row(l10n.summaryChannel, l10n.channelEmailOnly),
        ],
      ),
    );
  }
}

/// Paket nə vaxta qədər açıq olacaq; qalan günlər itmirsə, yaşıl.
class _EndNote extends StatelessWidget {
  const _EndNote({required this.state});

  final PaymentState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kept = state.kept;
    if (kept == null) {
      return NoteBox(text: l10n.payUntil(Formatters.date(state.endsAt(DateTime.now()))), icon: Icons.event_rounded);
    }
    // Saytdakı kimi: tarix və saat (Bakı vaxtı ilə).
    final date = '${Formatters.date(kept.end)} ${Formatters.time(kept.end)}';
    final text = switch (kept) {
      KeptDays(how: KeptHow.money, from: final from?) => l10n.daysKeptMoney(
          PlanCodeUi(from).name(l10n),
          kept.left,
          PlanCodeUi(state.planCode).name(l10n),
          kept.days,
          date,
        ),
      _ => l10n.daysKept(date),
    };
    return NoteBox(text: text, icon: Icons.event_available_rounded, positive: true);
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      onTap: selected ? null : onTap,
      border: Border.all(color: selected ? p.primary : (p.cardBorder ?? Colors.transparent), width: selected ? 2 : 1),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          AppRadio(selected: selected, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: context.text.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}

class _CardBrands extends StatelessWidget {
  const _CardBrands();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    BoxDecoration frame() => BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: p.border),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 26,
          padding: const EdgeInsets.symmetric(horizontal: 7),
          alignment: Alignment.center,
          decoration: frame(),
          child: const Text(
            'VISA',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, fontStyle: FontStyle.italic, color: AppColors.blue900),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          height: 26,
          width: 38,
          decoration: frame(),
          child: const Stack(
            alignment: Alignment.center,
            children: [
              Positioned(left: 7, child: _Dot(color: Color(0xFFEB001B))),
              Positioned(right: 7, child: _Dot(color: Color(0xFFF79E1B))),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 15,
        height: 15,
        decoration: BoxDecoration(color: color.withValues(alpha: .9), shape: BoxShape.circle),
      );
}

class _Totals extends StatelessWidget {
  const _Totals({required this.amount});

  final double amount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            children: [
              Expanded(child: Text(label, style: context.text.bodyMedium)),
              Text(value, style: context.text.titleSmall),
            ],
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          row(l10n.priceRow, '${Formatters.amount2(amount)} ₼'),
          row(l10n.vatRow, l10n.vatIncluded),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: p.border),
          ),
          Row(
            children: [
              Expanded(child: Text(l10n.totalRow, style: context.text.titleMedium)),
              Text(
                '${Formatters.amount2(amount)} ₼',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: p.primary, letterSpacing: -.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
