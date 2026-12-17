import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/extensions/link_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../domain/entities/past_tender.dart';
import '../intel_labels.dart';

/// Nəticəsi məlum olan tender. Kart etender.gov.az səhifəsini, tərəflərin adı profillərini açır.
class PastTenderCard extends StatelessWidget {
  const PastTenderCard({super.key, required this.tender});

  final PastTender tender;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final t = tender;
    final price = t.cancelled ? t.estimate : t.price;
    final diff = t.diffPct;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      onTap: () => context.openLink(t.sourceUrl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ['#${t.id}', ?t.type?.label(l10n), if (t.date case final d?) Formatters.date(d)].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.north_east_rounded, size: 16, color: p.textMuted),
            ],
          ),
          const SizedBox(height: 6),
          Text(t.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
          const SizedBox(height: 8),
          if (t.buyerName case final name?)
            _Party(
              icon: Icons.apartment_rounded,
              name: name,
              onTap: t.buyerKey == null ? null : () => context.push(AppRoutes.buyer(t.buyerKey!)),
            ),
          if (t.winnerName case final name?)
            _Party(
              icon: Icons.emoji_events_outlined,
              name: name,
              onTap: t.winnerKey == null ? null : () => context.push(AppRoutes.competitor(t.winnerKey!)),
            ),
          if (t.cancelled && t.cancelReason != null) _Party(icon: Icons.block_rounded, name: t.cancelReason!),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  price == null ? l10n.budgetUnknown : Formatters.money(price),
                  style: context.text.titleMedium?.copyWith(color: price == null ? p.textMuted : null),
                ),
              ),
              if (!t.cancelled && diff != null)
                StatusBadge(
                  label: diffText(diff),
                  tone: switch (diffText(diff)) {
                    '0%' => BadgeTone.neutral,
                    _ => diff < 0 ? BadgeTone.success : BadgeTone.danger,
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Party extends StatelessWidget {
  const _Party({required this.icon, required this.name, this.onTap});

  final IconData icon;
  final String name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 17, color: p.textMuted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  height: 1.3,
                  color: onTap == null ? p.textSecondary : p.primaryStrong,
                  fontWeight: onTap == null ? null : FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
