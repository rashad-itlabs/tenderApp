import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../intel/presentation/widgets/party_row.dart';
import '../../../tenders/presentation/tender_labels.dart';
import '../../domain/entities/purchase_plan.dart';
import '../bloc/plan_follows/plan_follows_bloc.dart';
import '../market_labels.dart';
import '../market_links.dart';
import 'purchase_history_sheet.dart';

/// Planlaşdırılan bir satınalma.
class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.line, required this.hasHistory, this.shownBuyerKey});

  final PlanLine line;

  /// "Əvvəl necə alınıb" açıqdır.
  final bool hasHistory;

  /// Siyahı artıq bu təşkilat üzrədirsə, adı ora bir daha aparmır.
  final String? shownBuyerKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final followed = context.select((PlanFollowsBloc b) => b.state.isFollowed(line));
    final openTender = context.tenderLink(id: line.tenderId, externalUrl: line.externalUrl);
    final canToggle = followed || line.canFollow;
    return AppCard(
      padding: EdgeInsets.fromLTRB(16, canToggle ? 6 : 14, canToggle ? 6 : 14, 12),
      onTap: openTender,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(label: line.state.label(l10n), tone: line.state.tone),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  line.month == null ? l10n.planMonthUnknown : context.monthOf(line.month!),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: p.textSecondary),
                ),
              ),
              if (canToggle)
                IconButton(
                  tooltip: followed ? l10n.followingButton : l10n.followButton,
                  icon: Icon(
                    followed ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: followed ? p.primary : p.textMuted,
                  ),
                  onPressed: () => context.read<PlanFollowsBloc>().add(PlanFollowToggled(line)),
                ),
            ],
          ),
          SizedBox(height: canToggle ? 0 : 8),
          Padding(
            padding: EdgeInsets.only(right: canToggle ? 8 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.title, maxLines: 4, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
                const SizedBox(height: 4),
                Text(
                  [
                    line.method?.label(l10n) ?? l10n.methodOther,
                    ?line.category?.label(l10n),
                    if (line.state == PlanState.added && line.addedAt != null)
                      l10n.planAddedOn(Formatters.date(line.addedAt!)),
                  ].join(' · '),
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: 6),
                if (line.buyerName case final name?)
                  PartyRow(
                    icon: Icons.apartment_rounded,
                    name: name,
                    onTap: context.buyerLink(
                      line.buyerKey,
                      hasProfile: line.buyerHasProfile,
                      otherwise: line.buyerKey == shownBuyerKey
                          ? null
                          : () => context.push(AppRoutes.plans, extra: PlanFilter(buyerKey: line.buyerKey)),
                    ),
                  ),
                if (line.amount case final amount?) ...[
                  const SizedBox(height: 6),
                  Text(priceText(amount, 'AZN'), style: context.text.titleMedium),
                ],
                if (hasHistory || openTender != null) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 18,
                    children: [
                      if (openTender != null) AppLink(label: l10n.openTenderLink, onTap: openTender),
                      if (hasHistory)
                        AppLink(label: l10n.historyTitle, onTap: () => showPurchaseHistory(context, line)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
