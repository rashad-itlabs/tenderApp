import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/field_error.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/widgets/auth_header.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../domain/entities/subscription.dart';
import '../bloc/payment/payment_bloc.dart';
import '../payment_args.dart';
import '../plan_labels.dart';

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
            listenWhen: (prev, curr) => curr.outcome != null && prev.outcome != curr.outcome,
            listener: (context, state) {
              final l10n = context.l10n;
              context.showSnack(
                state.outcome == PaymentOutcome.paid ? l10n.paymentSuccess : l10n.invoiceSent,
                tone: SnackTone.success,
              );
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
        final card = state.method == PaymentMethod.card;
        return Scaffold(
          extendBody: true,
          body: Column(
            children: [
              if (args.fromRegistration)
                RegistrationStepsHeader(
                  title: l10n.paymentTitle,
                  step: 2,
                  labels: [l10n.stepInfo, l10n.stepVerify, l10n.stepPayment],
                )
              else
                GradientHeader(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: HeaderAppBar(title: l10n.paymentTitle),
                ),
              Expanded(
                child: switch (state.status) {
                  LoadStatus.initial || LoadStatus.loading => const LoadingView(),
                  LoadStatus.failure => ErrorView(
                      message: state.failure!.localize(l10n),
                      onRetry: () => bloc.add(const PaymentStarted()),
                    ),
                  LoadStatus.success => ListView(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 20, AppSpacing.page, 150),
                      children: [
                        _Summary(state: state),
                        SectionHeader(title: l10n.paymentMethod),
                        _MethodCard(
                          selected: card,
                          title: l10n.methodCard,
                          subtitle: l10n.methodCardHint,
                          trailing: const _CardBrands(),
                          onTap: () => bloc.add(const PaymentMethodChanged(PaymentMethod.card)),
                          child: card ? _CardForm(state: state) : null,
                        ),
                        const SizedBox(height: 12),
                        _MethodCard(
                          selected: !card,
                          title: l10n.methodInvoice,
                          subtitle: l10n.methodInvoiceHint,
                          trailing: Icon(Icons.receipt_long_rounded, color: context.palette.textMuted),
                          onTap: () => bloc.add(const PaymentMethodChanged(PaymentMethod.invoice)),
                        ),
                        const SizedBox(height: 20),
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
                      AppButton(
                        label: card ? l10n.payButton(Formatters.amount2(state.amount)) : l10n.invoiceButton,
                        leading: card ? Icons.lock_rounded : Icons.receipt_long_rounded,
                        loading: state.submitStatus.isSubmitting,
                        onPressed: () {
                          FocusScope.of(context).unfocus();
                          bloc.add(const PaymentSubmitted());
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.secure3d, textAlign: TextAlign.center, style: context.text.bodySmall),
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
    final to = from.add(state.period.length).subtract(const Duration(days: 1));
    final categories = state.watched.isEmpty ? '—' : state.watched.map((c) => c.shortLabel(l10n)).join(', ');

    Widget row(String label, String value) => Padding(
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
          row(l10n.summaryCategories, categories),
          row(l10n.summaryChannel, plan.channelLabel(l10n)),
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
    this.child,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      onTap: selected ? null : onTap,
      border: Border.all(color: selected ? p.primary : (p.cardBorder ?? Colors.transparent), width: selected ? 2 : 1),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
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
              trailing,
            ],
          ),
          if (child != null) ...[const SizedBox(height: 14), child!],
        ],
      ),
    );
  }
}

class _CardForm extends StatelessWidget {
  const _CardForm({required this.state});

  final PaymentState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<PaymentBloc>();
    String? error(FieldError? e) => e.text(l10n, visible: state.showErrors);
    return AutofillGroup(
      child: Column(
        children: [
          AppTextField(
            hint: '0000 0000 0000 0000',
            prefixIcon: Icons.credit_card_rounded,
            keyboardType: TextInputType.number,
            monospace: true,
            autofillHints: const [AutofillHints.creditCardNumber],
            inputFormatters: const [CardNumberInputFormatter()],
            errorText: error(state.cardNumberError),
            onChanged: (v) => bloc.add(PaymentCardNumberChanged(v)),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  hint: l10n.cardExpiry,
                  keyboardType: TextInputType.number,
                  monospace: true,
                  autofillHints: const [AutofillHints.creditCardExpirationDate],
                  inputFormatters: const [CardExpiryInputFormatter()],
                  errorText: error(state.expiryError),
                  onChanged: (v) => bloc.add(PaymentExpiryChanged(v)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppTextField(
                  hint: l10n.cardCvv,
                  keyboardType: TextInputType.number,
                  obscure: true,
                  autofillHints: const [AutofillHints.creditCardSecurityCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                  errorText: error(state.cvvError),
                  onChanged: (v) => bloc.add(PaymentCvvChanged(v)),
                ),
              ),
            ],
          ),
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
