import 'package:intl/intl.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/formatters.dart';
import '../domain/entities/company.dart';
import '../domain/entities/intel.dart';
import '../domain/entities/past_tender.dart';

extension IntelFormat on AppLocalizations {
  /// 18234000000 → "18.2 mlrd ₼", 124500 → "124,500 ₼"
  String compactMoney(num value) {
    if (value >= 1e9) return '${valueBillion(_oneDigit(value / 1e9))} ₼';
    if (value >= 1e6) return '${valueMillion(_oneDigit(value / 1e6))} ₼';
    return Formatters.money(value);
  }

  String compactMoneyOrDash(num? value) => value == null ? '—' : compactMoney(value);
}

/// 12.35 → "12.4%", 8 → "8%"
String percentText(num value) => '${_oneDigit(value)}%';

/// Smetadan fərq: −12.4 → "−12.4%", məlum deyilsə "—".
String diffText(double? value) {
  if (value == null) return '—';
  final text = percentText(value.abs());
  if (text == '0%') return text;
  return value < 0 ? '−$text' : '+$text';
}

String _oneDigit(num value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

extension IntelPeriodUi on IntelPeriod {
  String label(AppLocalizations l10n) => switch (this) {
        IntelPeriod.all => l10n.periodAll,
        IntelPeriod.year => l10n.periodYear,
        IntelPeriod.quarter => l10n.periodQuarter,
      };
}

extension PastTenderSortUi on PastTenderSort {
  String label(AppLocalizations l10n) => switch (this) {
        PastTenderSort.newest => l10n.sortNewest,
        PastTenderSort.oldest => l10n.sortOldest,
        PastTenderSort.priceDesc => l10n.sortPriceDesc,
        PastTenderSort.priceAsc => l10n.sortPriceAsc,
        PastTenderSort.savings => l10n.sortSavings,
      };
}

extension CompetitorSortUi on CompetitorSort {
  String label(AppLocalizations l10n) => switch (this) {
        CompetitorSort.total => l10n.sortTotal,
        CompetitorSort.wins => l10n.sortWins,
        CompetitorSort.average => l10n.sortAverage,
        CompetitorSort.recent => l10n.sortLastWin,
        CompetitorSort.name => l10n.sortName,
      };
}

extension BuyerSortUi on BuyerSort {
  String label(AppLocalizations l10n) => switch (this) {
        BuyerSort.total => l10n.kpiContracts,
        BuyerSort.count => l10n.sortCompleted,
        BuyerSort.rate => l10n.sortRate,
        BuyerSort.recent => l10n.sortLastResult,
        BuyerSort.name => l10n.sortName,
      };
}

/// Qrafik sütunlarının dövr adları.
extension TimeGrainUi on TimeGrain {
  /// Oxun altındakı qısa ad.
  String axisLabel(DateTime start, String locale) => switch (this) {
        TimeGrain.month => DateFormat('MMM yy', locale).format(start),
        _ => DateFormat('dd.MM').format(start),
      };

  String fullLabel(DateTime start, String locale) => switch (this) {
        TimeGrain.day => Formatters.date(start),
        TimeGrain.week => '${DateFormat('dd.MM').format(start)} – '
            '${Formatters.date(DateTime(start.year, start.month, start.day + 6))}',
        TimeGrain.month => DateFormat('LLLL yyyy', locale).format(start),
      };
}
