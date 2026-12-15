import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/extensions/context_x.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/entities/tender.dart';
import '../bloc/saved/saved_tenders_bloc.dart';
import '../tender_labels.dart';
import 'category_tag.dart';

/// Tender kartı (ana səhifə, siyahı, seçilmişlər).
class TenderCard extends StatelessWidget {
  const TenderCard({super.key, required this.tender});

  final Tender tender;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.palette;
    final now = DateTime.now();
    final (badge, tone) = tender.deadlineBadge(l10n, now);
    final expired = tender.statusAt(now) == TenderStatus.expired;

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(AppRoutes.tender(tender.id)),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 20,
            child: Container(
              width: 4,
              height: 30,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: p.primaryGradient.colors,
                ),
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(4)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 8, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(child: CategoryTag(code: tender.category)),
                          const SizedBox(width: 10),
                          Text('#${tender.id}', style: context.text.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    SaveTenderButton(tender: tender),
                  ],
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Text(
                    tender.titleFor(Localizations.localeOf(context).languageCode),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(height: 1.32, color: expired ? p.textSecondary : null),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.account_balance_outlined, size: 16, color: p.textMuted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(tender.organization, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.bodyMedium),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 10, top: 12, bottom: 10),
                  child: Divider(color: p.divider, height: 1),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.estimatedBudget, style: context.text.bodySmall),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                tender.hasBudget ? Formatters.money(tender.budget!) : l10n.budgetUnknown,
                                style: TextStyle(
                                  fontSize: tender.hasBudget ? 21 : 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.3,
                                  color: tender.hasBudget ? p.success : p.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(l10n.deadline, style: context.text.bodySmall),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (tender.deadline case final deadline?) ...[
                                Icon(Icons.schedule_rounded, size: 16, color: p.textSecondary),
                                const SizedBox(width: 4),
                                Text(
                                  Formatters.shortDateTime(deadline),
                                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: p.textPrimary),
                                ),
                                const SizedBox(width: 8),
                              ],
                              StatusBadge(label: badge, tone: tone),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Əlfəcin düyməsi: vəziyyəti [SavedTendersBloc]-dan oxuyur.
class SaveTenderButton extends StatelessWidget {
  const SaveTenderButton({super.key, required this.tender, this.onHeader = false});

  final Tender tender;
  final bool onHeader;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final saved = context.select<SavedTendersBloc, bool>((b) => b.state.isSaved(tender.id));
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: context.l10n.navSaved,
      onPressed: () => toggleSavedTender(context, tender),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
        child: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          key: ValueKey(saved),
          size: 24,
          color: saved ? p.primary : p.textMuted,
        ),
      ),
    );
  }
}

/// Seçilmişlərə əlavə edir və ya silir, nəticəni bildirir.
void toggleSavedTender(BuildContext context, Tender tender) {
  final bloc = context.read<SavedTendersBloc>();
  final wasSaved = bloc.state.isSaved(tender.id);
  bloc.add(SavedTenderToggled(tender));
  context.showSnack(
    wasSaved ? context.l10n.savedRemoved : context.l10n.savedAdded,
    tone: wasSaved ? SnackTone.info : SnackTone.success,
  );
}

class TenderCardSkeleton extends StatelessWidget {
  const TenderCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Skeleton(width: 130, height: 26, radius: AppRadius.pill), Spacer(), Skeleton(width: 22, height: 22)]),
          SizedBox(height: 14),
          Skeleton(height: 16),
          SizedBox(height: 8),
          Skeleton(width: 220, height: 16),
          SizedBox(height: 12),
          Skeleton(width: 180, height: 12),
          SizedBox(height: 18),
          Row(children: [Skeleton(width: 110, height: 24), Spacer(), Skeleton(width: 120, height: 24)]),
        ],
      ),
    );
  }
}
