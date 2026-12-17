import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/status_badge.dart';
import '../../intel/domain/entities/intel.dart';
import '../../intel/presentation/intel_labels.dart';
import '../domain/entities/contract.dart';
import '../domain/entities/purchase_plan.dart';

/// "124,500 ₼", "100.50 USD"; valyuta məlum deyilsə, yalnız rəqəm.
String priceText(double amount, String currency) {
  final number = amount == amount.roundToDouble() ? Formatters.amount(amount) : Formatters.amount2(amount);
  return '$number ${currency == 'AZN' ? '₼' : currency}'.trimRight();
}

extension MonthLabel on BuildContext {
  /// "yanvar 2027"
  String monthOf(DateTime month) => TimeGrain.month.fullLabel(month, Localizations.localeOf(this).languageCode);
}

extension PlanStateUi on PlanState {
  String label(AppLocalizations l10n) => switch (this) {
        PlanState.planned => l10n.planStatePlanned,
        PlanState.added => l10n.planStateAdded,
        PlanState.late => l10n.planStateLate,
        PlanState.announced => l10n.planStateAnnounced,
        PlanState.gone => l10n.planStateGone,
      };

  BadgeTone get tone => switch (this) {
        PlanState.planned || PlanState.gone => BadgeTone.neutral,
        PlanState.added => BadgeTone.primary,
        PlanState.late => BadgeTone.warning,
        PlanState.announced => BadgeTone.success,
      };
}

extension PlanMethodUi on PlanMethod {
  String label(AppLocalizations l10n) => switch (this) {
        PlanMethod.quotation => l10n.typeQuotation,
        PlanMethod.open => l10n.typeOpen,
        PlanMethod.openLarge => l10n.methodOpenLarge,
        PlanMethod.proposals => l10n.typeProposals,
        PlanMethod.twoStage => l10n.typeOpenTwoStage,
        PlanMethod.singleSource => l10n.methodSingle,
      };
}

extension PlanSortUi on PlanSort {
  String label(AppLocalizations l10n) => switch (this) {
        PlanSort.month => l10n.planSortMonth,
        PlanSort.newest => l10n.planSortNewest,
        PlanSort.buyer => l10n.planSortBuyer,
      };
}

extension PlanTileUi on PlanTile {
  /// `null` — təşkilatların sayı: düymə deyil, siyahının başlığında yazılır.
  String? label(AppLocalizations l10n) => switch (kind) {
        PlanTileKind.mine => l10n.plansTileMine,
        PlanTileKind.openToAll => l10n.plansTileOpen,
        PlanTileKind.added => days == 1 ? l10n.plansTileToday : l10n.plansTileWeek,
        PlanTileKind.buyers => null,
      };
}

extension ContractKindUi on ContractKind {
  String label(AppLocalizations l10n) => switch (this) {
        ContractKind.tender => l10n.typeOpen,
        ContractKind.quotation => l10n.typeQuotation,
        ContractKind.proposals => l10n.typeProposals,
        ContractKind.single => l10n.methodSingle,
        ContractKind.direct => l10n.methodDirect,
        ContractKind.other => l10n.methodOther,
      };
}

extension ContractSortUi on ContractSort {
  String label(AppLocalizations l10n, {required bool ending}) => switch (this) {
        ContractSort.standard => ending ? l10n.contractSortExpected : l10n.sortNewest,
        ContractSort.oldest => l10n.sortOldest,
        ContractSort.endsSoon => l10n.sortEndingSoon,
        ContractSort.amountDesc => l10n.sortPriceDesc,
        ContractSort.amountAsc => l10n.sortPriceAsc,
      };
}

extension RenewalReasonUi on RenewalReason {
  String label(AppLocalizations l10n) => switch (this) {
        RenewalReason.announced => l10n.reasonAnnounced,
        RenewalReason.planned => l10n.reasonPlanned,
        RenewalReason.repeats => l10n.reasonRepeats,
        RenewalReason.continuous => l10n.reasonContinuous,
        RenewalReason.once => l10n.reasonOnce,
      };

  BadgeTone get tone => switch (this) {
        RenewalReason.announced => BadgeTone.success,
        RenewalReason.planned || RenewalReason.repeats => BadgeTone.primary,
        RenewalReason.continuous || RenewalReason.once => BadgeTone.neutral,
      };
}

extension RenewalUi on Renewal {
  /// Əlamətin sübutu: son tarix, alındığı illər və s.; deyiləsi əlavə söz yoxdursa, `null`.
  String? proof(AppLocalizations l10n) => switch (reason) {
        RenewalReason.announced => deadline == null ? null : l10n.reasonDeadline(Formatters.date(deadline!)),
        RenewalReason.planned => null,
        RenewalReason.repeats => _rhythm(l10n),
        RenewalReason.continuous => l10n.reasonContinuousText,
        RenewalReason.once => l10n.reasonOnceText,
      };

  /// "2024, 2025, 2026: hər il".
  String? _rhythm(AppLocalizations l10n) {
    if (years.isEmpty) return null;
    const shown = 4;
    final inRow = years.last - years.first == years.length - 1;
    final named = inRow && years.length > shown
        ? '${years.first}–${years.last}'
        : years.skip(years.length > shown ? years.length - shown : 0).join(', ');
    final often = switch (everyMonths) {
      null => null,
      < 9 => l10n.rhythmOften,
      <= 14 => l10n.rhythmYearly,
      >= 21 && <= 27 => l10n.rhythmTwoYears,
      final months => l10n.rhythmMonths(months),
    };
    return often == null ? named : '$named: $often';
  }
}
