import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure_message.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/payment.dart';
import '../bloc/payments/payments_bloc.dart';
import '../plan_labels.dart';

/// Ödəniş tarixçəsi.
class PaymentsPage extends StatelessWidget {
  const PaymentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PaymentsBloc>()..add(const PaymentsStarted()),
      child: const _PaymentsView(),
    );
  }
}

class _PaymentsView extends StatelessWidget {
  const _PaymentsView();

  Future<void> _refresh(BuildContext context) {
    final completer = Completer<void>();
    context.read<PaymentsBloc>().add(PaymentsStarted(completer: completer));
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Column(
        children: [
          GradientHeader(
            padding: const EdgeInsets.only(bottom: 14),
            child: HeaderAppBar(title: l10n.menuPayments),
          ),
          Expanded(
            child: BlocBuilder<PaymentsBloc, PaymentsState>(
              builder: (context, state) {
                if (state.payments.isEmpty && state.status.isLoading) return const LoadingView();
                return RefreshIndicator(
                  onRefresh: () => _refresh(context),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.page, 18, AppSpacing.page, 40),
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      if (state.payments.isNotEmpty)
                        AppCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (final (i, payment) in state.payments.indexed) ...[
                                if (i > 0) Divider(color: context.palette.divider, height: 1),
                                _PaymentRow(payment: payment),
                              ],
                            ],
                          ),
                        )
                      else if (state.status == LoadStatus.failure)
                        ErrorView(
                          message: state.failure!.localize(l10n),
                          onRetry: () => context.read<PaymentsBloc>().add(const PaymentsStarted()),
                        )
                      else
                        EmptyView(
                          icon: Icons.receipt_long_outlined,
                          title: l10n.paymentsEmpty,
                          subtitle: l10n.paymentsEmptyHint,
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment});

  final Payment payment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = payment.paidAt ?? payment.createdAt;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
      child: Row(
        children: [
          IconBox(icon: (payment.method ?? PaymentMethod.bankCard).icon, size: 46, iconSize: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${payment.plan.fullName(l10n)} · ${payment.period.label(l10n)}',
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  ['#${payment.orderId}', if (at != null) Formatters.dateTime(at)].join(' · '),
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${Formatters.amount2(payment.amount)} ₼', style: context.text.titleSmall),
              const SizedBox(height: 4),
              StatusBadge(label: payment.status.label(l10n), tone: payment.status.tone),
            ],
          ),
        ],
      ),
    );
  }
}
