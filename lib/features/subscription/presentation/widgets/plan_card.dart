import 'package:flutter/material.dart';

import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/subscription_plan.dart';
import '../plan_labels.dart';

/// Paket kartı: seçiləndə qradiyent fonda açılır, xüsusiyyətlər və düymə görünür.
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.plan,
    required this.period,
    required this.selected,
    required this.isCurrent,
    required this.onSelect,
    required this.onSubscribe,
  });

  final SubscriptionPlan plan;
  final BillingPeriod period;
  final bool selected;
  final bool isCurrent;
  final VoidCallback onSelect;
  final VoidCallback onSubscribe;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: selected ? _Expanded(card: this) : _Collapsed(card: this),
    );
  }
}

class _Collapsed extends StatelessWidget {
  const _Collapsed({required this.card});

  final PlanCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final plan = card.plan;
    return AppCard(
      onTap: card.onSelect,
      padding: const EdgeInsets.fromLTRB(16, 16, 18, 16),
      child: Row(
        children: [
          const AppRadio(selected: false),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(plan.code.fullName(l10n), style: context.text.titleMedium),
                    if (card.isCurrent) StatusBadge(label: l10n.currentPlanBadge, tone: BadgeTone.primary),
                    if (plan.isAdvised && !card.isCurrent) StatusBadge(label: l10n.planAdvice, tone: BadgeTone.neutral),
                  ],
                ),
                const SizedBox(height: 3),
                Text(plan.code.description(l10n), style: context.text.bodySmall, maxLines: 2),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${Formatters.amount(plan.price(card.period))} ₼',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: p.textPrimary, letterSpacing: -.4),
              ),
              Text(card.period.per(l10n), style: context.text.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _Expanded extends StatelessWidget {
  const _Expanded({required this.card});

  final PlanCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plan = card.plan;
    final yearly = card.period == BillingPeriod.yearly;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.blue900, AppColors.blue700, AppColors.blue500],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: context.palette.primaryShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppRadio(selected: true, onColor: true, size: 24),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          plan.code.fullName(l10n),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.white),
                        ),
                        if (card.isCurrent)
                          StatusBadge(label: l10n.currentPlanBadge, tone: BadgeTone.glass)
                        else if (plan.isAdvised)
                          StatusBadge(label: l10n.planAdvice, tone: BadgeTone.glass),
                      ],
                    ),
                    Text(
                      plan.code.description(l10n),
                      style: const TextStyle(fontSize: 13, color: AppPalette.onHeaderMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text.rich(
            TextSpan(
              text: '${Formatters.amount(plan.price(card.period))} ₼',
              style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: AppColors.white, letterSpacing: -1.5, height: 1.1),
              children: [
                TextSpan(
                  text: ' ${card.period.per(l10n)}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0, color: AppPalette.onHeaderMuted),
                ),
              ],
            ),
          ),
          if (yearly) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${Formatters.amount(plan.yearlyListPrice)} ₼',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppPalette.onHeaderFaint,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppPalette.onHeaderFaint,
                  ),
                ),
                if (plan.yearlySaving > 0)
                  Text(
                    l10n.yearlySaving(Formatters.amount(plan.yearlySaving.round())),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.emerald300),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              l10n.yearlyMonthlyEquivalent(Formatters.amount(plan.yearlyMonthlyEquivalent.round())),
              style: const TextStyle(fontSize: 13, color: AppPalette.onHeaderMuted),
            ),
          ],
          const SizedBox(height: 14),
          for (final f in plan.features)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Paketdə olmayan imkan: boz, işarəsiz.
                  Icon(
                    f.included ? Icons.check_rounded : Icons.remove_rounded,
                    size: 20,
                    color: f.included ? AppColors.white : AppPalette.onHeaderFaint,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      f.label(l10n),
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.35,
                        fontWeight: f.highlighted ? FontWeight.w800 : FontWeight.w500,
                        color: !f.included
                            ? AppPalette.onHeaderFaint
                            : f.highlighted
                                ? AppColors.white
                                : AppPalette.onHeaderMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          // Öz paketini də uzatmaq olar: qalan günlər itmir, yeni bitmə tarixi ödəniş addımında görünür.
          AppButton(
            label: card.isCurrent ? l10n.renewPlan : (yearly ? l10n.subscribeYearly : l10n.subscribeMonthly),
            variant: AppButtonVariant.white,
            onPressed: card.onSubscribe,
          ),
        ],
      ),
    );
  }
}
