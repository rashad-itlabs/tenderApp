import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/widgets/status_badge.dart';
import '../domain/entities/tender.dart';
import '../domain/entities/tender_category.dart';
import '../domain/entities/tender_filter.dart';

/// Domain enum-larının UI təqdimatı (mətn, ikon, ton).
extension CategoryCodeUi on CategoryCode {
  String label(AppLocalizations l10n) => switch (this) {
        CategoryCode.construction => l10n.catConstruction,
        CategoryCode.it => l10n.catIt,
        CategoryCode.medical => l10n.catMedical,
        CategoryCode.transport => l10n.catTransport,
        CategoryCode.food => l10n.catFood,
        CategoryCode.furniture => l10n.catFurniture,
        CategoryCode.security => l10n.catSecurity,
        CategoryCode.energy => l10n.catEnergy,
        CategoryCode.services => l10n.catServices,
        CategoryCode.other => l10n.catOther,
      };

  /// Qısa ad (məs. "İT"): ilk sözdən.
  String shortLabel(AppLocalizations l10n) => label(l10n).split(RegExp(r'\s+|,')).first;

  IconData get icon => switch (this) {
        CategoryCode.construction => Icons.construction_rounded,
        CategoryCode.it => Icons.computer_rounded,
        CategoryCode.medical => Icons.medical_services_outlined,
        CategoryCode.transport => Icons.local_shipping_outlined,
        CategoryCode.food => Icons.agriculture_outlined,
        CategoryCode.furniture => Icons.chair_outlined,
        CategoryCode.security => Icons.shield_outlined,
        CategoryCode.energy => Icons.bolt_rounded,
        CategoryCode.services => Icons.business_center_outlined,
        CategoryCode.other => Icons.category_outlined,
      };
}

extension ProcurementTypeUi on ProcurementType {
  String label(AppLocalizations l10n) => switch (this) {
        ProcurementType.open => l10n.typeOpen,
        ProcurementType.openTwoStage => l10n.typeOpenTwoStage,
        ProcurementType.quotation => l10n.typeQuotation,
        ProcurementType.proposals => l10n.typeProposals,
      };
}

extension TenderStatusUi on TenderStatus {
  String label(AppLocalizations l10n) => switch (this) {
        TenderStatus.active => l10n.statusActive,
        TenderStatus.urgent => l10n.statusUrgent,
        TenderStatus.expired => l10n.statusExpired,
      };

  BadgeTone get tone => switch (this) {
        TenderStatus.active => BadgeTone.success,
        TenderStatus.urgent => BadgeTone.warning,
        TenderStatus.expired => BadgeTone.neutral,
      };
}

extension TenderUi on Tender {
  /// Özəl elanların satınalma növü olmur.
  String typeLabel(AppLocalizations l10n) => isPrivate ? l10n.typePrivate : type?.label(l10n) ?? '—';

  /// Kartdakı qısa nişan: "18 gün", "Sabah", "Bugün", "Bitib".
  (String, BadgeTone) deadlineBadge(AppLocalizations l10n, DateTime now) {
    if (statusAt(now) == TenderStatus.expired) return (l10n.statusExpired, BadgeTone.neutral);
    final days = calendarDaysLeft(now);
    if (days == null) return (l10n.statusActive, BadgeTone.success);
    if (days <= 0) return (l10n.today, BadgeTone.danger);
    if (days == 1) return (l10n.tomorrow, BadgeTone.danger);
    return (l10n.daysShort(days), days <= 3 ? BadgeTone.warning : BadgeTone.success);
  }
}

extension TenderSortUi on TenderSort {
  String label(AppLocalizations l10n) => switch (this) {
        TenderSort.newest => l10n.sortNewest,
        TenderSort.endingSoon => l10n.sortEndingSoon,
        TenderSort.budgetDesc => l10n.sortBudgetDesc,
        TenderSort.budgetAsc => l10n.sortBudgetAsc,
        TenderSort.oldest => l10n.sortOldest,
      };
}

extension QuickFilterUi on QuickFilter {
  String label(AppLocalizations l10n) => switch (this) {
        QuickFilter.all => l10n.commonAll,
        QuickFilter.active => l10n.quickActive,
        QuickFilter.last3 => l10n.quickLast3,
        QuickFilter.today => l10n.quickToday,
        QuickFilter.last7 => l10n.quickLast7,
        QuickFilter.withBudget => l10n.quickWithBudget,
      };
}

extension PublishedPeriodUi on PublishedPeriod {
  String label(AppLocalizations l10n) => switch (this) {
        PublishedPeriod.all => l10n.commonAll,
        PublishedPeriod.today => l10n.periodToday,
        PublishedPeriod.last3 => l10n.periodLast3,
        PublishedPeriod.last7 => l10n.periodLast7,
        PublishedPeriod.last30 => l10n.periodLast30,
      };
}

extension DeadlineStatusUi on DeadlineStatus {
  String label(AppLocalizations l10n) => switch (this) {
        DeadlineStatus.all => l10n.commonAll,
        DeadlineStatus.activeOnly => l10n.statusActiveOnly,
        DeadlineStatus.urgent => l10n.statusUrgent3,
        DeadlineStatus.endingIn7 => l10n.statusEnding7,
        DeadlineStatus.expired => l10n.statusExpiredFilter,
      };
}
