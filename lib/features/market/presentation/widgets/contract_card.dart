import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../intel/presentation/widgets/party_row.dart';
import '../../domain/entities/contract.dart';
import '../market_labels.dart';
import '../market_links.dart';

/// Bir müqavilə; tezliklə bitəndə altında niyə yenə alınacağı yazılır.
class ContractCard extends StatelessWidget {
  const ContractCard({super.key, required this.contract, this.shownBuyerKey, this.shownSupplierKey});

  final Contract contract;

  /// Siyahı artıq bu tərəf üzrədirsə, adı ora bir daha aparmır.
  final String? shownBuyerKey;
  final String? shownSupplierKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final c = contract;
    final openTender = context.tenderLink(id: c.tenderId, externalUrl: c.externalUrl);
    final days = c.daysLeft;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      onTap: openTender,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    c.kind.label(l10n),
                    if (c.signedOn case final date?) l10n.contractSigned(Formatters.date(date)),
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (c.withoutTender) ...[
                const SizedBox(width: 8),
                // Bu yalnız alış üsuludur, xəbərdarlıq deyil.
                StatusBadge(label: l10n.contractWithout, tone: BadgeTone.neutral),
              ] else if (openTender != null) ...[
                const SizedBox(width: 8),
                Icon(
                  c.tenderId == null ? Icons.north_east_rounded : Icons.chevron_right_rounded,
                  size: c.tenderId == null ? 16 : 20,
                  color: p.textMuted,
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(c.title ?? l10n.contractNameless, maxLines: 4, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
          const SizedBox(height: 8),
          if (c.buyerName case final name?)
            PartyRow(
              icon: Icons.apartment_rounded,
              name: name,
              onTap: c.buyerKey == shownBuyerKey && !c.buyerHasProfile
                  ? null
                  : context.buyerLink(
                      c.buyerKey,
                      hasProfile: c.buyerHasProfile,
                      otherwise: () =>
                          context.push(AppRoutes.contracts, extra: ContractFilter(buyerKey: c.buyerKey, companyName: name)),
                    ),
            ),
          if (c.supplierName case final name?)
            PartyRow(
              icon: Icons.business_center_outlined,
              name: name,
              onTap: c.supplierKey == shownSupplierKey && !c.supplierHasProfile
                  ? null
                  : context.supplierLink(c.supplierKey, name, hasProfile: c.supplierHasProfile),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                c.amount == null ? l10n.amountUnknown : priceText(c.amount!, c.currency),
                style: context.text.titleMedium?.copyWith(color: c.amount == null ? p.textMuted : null),
              ),
              if (c.endsOn case final date?)
                Text(
                  days != null && days < 0
                      ? l10n.contractEnded(Formatters.date(date))
                      : l10n.contractEnds(Formatters.date(date)),
                  style: context.text.bodySmall,
                ),
            ],
          ),
          if (c.renewal case final renewal?) ...[
            const SizedBox(height: 10),
            _RenewalBox(renewal: renewal, daysLeft: days),
          ],
        ],
      ),
    );
  }
}

/// Niyə yeni tender ola bilər və nə vaxt.
class _RenewalBox extends StatelessWidget {
  const _RenewalBox({required this.renewal, this.daysLeft});

  final Renewal renewal;
  final int? daysLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final r = renewal;
    final expected = r.expected;
    final plan = r.plan;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(color: p.inputFill, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(label: r.reason.label(l10n), tone: r.reason.tone),
              if (daysLeft case final days? when days >= 0)
                Text(
                  l10n.contractDaysLeft(days),
                  style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: p.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            [
              ?r.proof(l10n),
              // Elan olunmuş tenderin ayı yox, son tarixi vacibdir.
              if (expected != null && r.reason != RenewalReason.announced) l10n.reasonExpected(context.monthOf(expected)),
            ].join('\n'),
            style: context.text.bodySmall?.copyWith(height: 1.45),
          ),
          if (r.tenderId case final id?)
            AppLink(label: l10n.openTenderLink, onTap: () => context.push(AppRoutes.tender(id)))
          else if (plan != null)
            AppLink(label: l10n.reasonPlanLink, onTap: () => context.push(AppRoutes.plans, extra: plan)),
        ],
      ),
    );
  }
}
