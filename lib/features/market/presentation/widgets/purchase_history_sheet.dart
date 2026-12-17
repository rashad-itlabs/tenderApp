import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/misc.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../intel/presentation/intel_labels.dart';
import '../../../intel/presentation/widgets/intel_parts.dart';
import '../../../intel/presentation/widgets/party_row.dart';
import '../../../subscription/presentation/widgets/locked_view.dart';
import '../../domain/entities/contract.dart';
import '../../domain/entities/purchase_plan.dart';
import '../bloc/market_blocs.dart';
import '../market_labels.dart';
import '../market_links.dart';

/// "Əvvəl necə alınıb": təşkilat bunu əvvəl kimdən və neçəyə alıb.
void showPurchaseHistory(BuildContext context, PlanLine line) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    builder: (sheet) => BlocProvider(
      create: (_) => sl<PurchaseHistoryBloc>(param1: line.id)..add(const IntelDetailRefreshed()),
      child: _HistorySheet(line: line, page: context),
    ),
  );
}

class _HistorySheet extends StatelessWidget {
  const _HistorySheet({required this.line, required this.page});

  final PlanLine line;

  /// Keçidlər pəncərə bağlanandan sonra açılır, ona görə səhifənin öz konteksti lazımdır.
  final BuildContext page;

  /// Əvvəlcə pəncərəni bağlayır, sonra keçidi açır.
  static VoidCallback? _closing(BuildContext context, VoidCallback? open) => open == null
      ? null
      : () {
          Navigator.of(context).pop();
          open();
        };

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .85),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, 14, AppSpacing.page, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.historyTitle, style: context.text.headlineSmall),
                  const SizedBox(height: 4),
                  Text(line.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.bodySmall),
                ],
              ),
            ),
            Flexible(
              child: BlocBuilder<PurchaseHistoryBloc, PurchaseHistoryState>(
                builder: (context, state) => switch (state) {
                  PurchaseHistoryState(:final data?) => ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(AppSpacing.page, 4, AppSpacing.page, 24),
                      children: _content(context, data),
                    ),
                  PurchaseHistoryState(status: LoadStatus.failure, :final failure?) => FailureView(
                      failure: failure,
                      onRetry: () => context.read<PurchaseHistoryBloc>().add(const IntelDetailRefreshed()),
                    ),
                  _ => const Padding(padding: EdgeInsets.symmetric(vertical: 48), child: LoadingView()),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, PurchaseHistory h) {
    final l10n = context.l10n;
    final (low, high) = (h.minPrice, h.maxPrice);
    return [
      if (h.count == 0)
        Text(l10n.historyNone, style: context.text.bodyMedium)
      else ...[
        if (!h.same) ...[
          Text(h.paid ? l10n.historyNotSame : l10n.historyNotSameFree, style: context.text.bodyMedium),
          const SizedBox(height: 12),
        ],
        KpiGrid(
          items: [
            h.same
                ? Kpi(l10n.historyBought, l10n.historyTimes(h.count))
                : Kpi(l10n.historySimilar, '${h.count}'),
            if (h.firstYear case final year?) Kpi(l10n.historyFirst, '$year'),
            if (low != null && high != null)
              Kpi(l10n.historyPrices, low == high ? Formatters.money(low) : '${Formatters.amount(low)} – ${Formatters.money(high)}'),
            if (h.leader case final leader?) Kpi(l10n.historyLeader, '${leader.won} / ${h.count}', note: leader.name),
          ],
        ),
      ],
      if (h.count > 0 && !h.paid) ...[
        const SizedBox(height: 12),
        Text(l10n.historyLocked, style: context.text.bodyMedium),
        Align(
          alignment: Alignment.centerLeft,
          child: AppLink(label: l10n.choosePlan, onTap: _closing(context, () => page.push(AppRoutes.pricing))),
        ),
      ],
      for (final purchase in h.purchases) ...[
        const SizedBox(height: 10),
        _Purchase(
          purchase: purchase,
          onTap: _closing(
            context,
            page.tenderLink(id: purchase.tenderId, externalUrl: purchase.externalUrl) ?? _contracts(h, purchase),
          ),
          onWinner: _closing(
            context,
            page.supplierLink(purchase.winnerKey, purchase.winnerName, hasProfile: purchase.winnerHasProfile),
          ),
        ),
      ],
      if (h.tenderCount > 0 && h.buyerKey != null) ...[
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: AppLink(
            label: l10n.historyAllTenders(h.tenderCount),
            onTap: _closing(context, () => page.push(AppRoutes.buyer(h.buyerKey!))),
          ),
        ),
      ],
    ];
  }

  /// Tenderi bilinməyən alış: bu iki tərəfin müqavilələri.
  VoidCallback? _contracts(PurchaseHistory h, PastPurchase purchase) =>
      h.buyerKey == null || purchase.winnerKey == null
          ? null
          : () => page.push(
                AppRoutes.contracts,
                extra: ContractFilter(
                  buyerKey: h.buyerKey,
                  supplierKey: purchase.winnerKey,
                  companyName: purchase.winnerName,
                ),
              );
}

class _Purchase extends StatelessWidget {
  const _Purchase({required this.purchase, required this.onTap, required this.onWinner});

  final PastPurchase purchase;
  final VoidCallback? onTap;
  final VoidCallback? onWinner;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final diff = purchase.diffPct;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      color: p.inputFill,
      shadow: const [],
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              if (purchase.date case final date?) Formatters.date(date),
              if (purchase.fromContract) l10n.historyContract,
            ].join(' · '),
            style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(purchase.title, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
          if (purchase.winnerName case final name?) ...[
            const SizedBox(height: 4),
            PartyRow(icon: Icons.emoji_events_outlined, name: name, onTap: onWinner),
          ],
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  purchase.price == null ? l10n.amountUnknown : priceText(purchase.price!, purchase.currency),
                  style: context.text.titleMedium?.copyWith(color: purchase.price == null ? p.textMuted : null),
                ),
              ),
              if (diff != null)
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
