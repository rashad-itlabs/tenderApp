import 'package:equatable/equatable.dart';

enum PlanCode {
  starter,
  pro,
  enterprise;

  static PlanCode fromKey(String key) => PlanCode.values.firstWhere((e) => e.name == key, orElse: () => PlanCode.starter);
}

enum BillingPeriod {
  monthly(Duration(days: 30)),
  yearly(Duration(days: 365));

  const BillingPeriod(this.length);

  final Duration length;

  static BillingPeriod fromKey(String? key) => key == 'yearly' ? BillingPeriod.yearly : BillingPeriod.monthly;
}

enum PlanFeatureType {
  /// Yeni tender məktubları: [PlanFeature.value] sahə.
  letters,

  /// Yeni tender məktubları: bütün sahələr.
  lettersAll,
  allFields,
  files,
  filesFromPro,

  /// Ümumi panel: [PlanFeature.value] nəfərə qədər.
  team,
}

class PlanFeature extends Equatable {
  const PlanFeature(this.type, {this.value, this.highlighted = false, this.included = true});

  final PlanFeatureType type;

  /// Məs. sahə sayı, komandada nəfər sayı.
  final int? value;
  final bool highlighted;

  /// `false` — bu paketdə yoxdur: boz yazılır, işarəsiz.
  final bool included;

  @override
  List<Object?> get props => [type, value, highlighted, included];
}

class SubscriptionPlan extends Equatable {
  const SubscriptionPlan({
    required this.code,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.yearlyListPrice,
    required this.features,
    this.categoryLimit,
    this.isAdvised = false,
  });

  final PlanCode code;
  final double monthlyPrice;
  final double yearlyPrice;

  /// Endirimsiz illik qiymət (üstündən xətt çəkilir).
  final double yearlyListPrice;
  final List<PlanFeature> features;

  /// `null` — limitsiz.
  final int? categoryLimit;

  /// Kartda "Tövsiyə edirik" yazılır.
  final bool isAdvised;

  double price(BillingPeriod period) => period == BillingPeriod.monthly ? monthlyPrice : yearlyPrice;

  double get yearlyMonthlyEquivalent => yearlyPrice / 12;

  /// İllik ödənişdə qənaət: endirimsiz qiymətlə fərq.
  double get yearlySaving => yearlyListPrice - yearlyPrice;

  @override
  List<Object?> get props => [code, monthlyPrice, yearlyPrice, yearlyListPrice, features, categoryLimit, isAdvised];
}
