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
  emailAddresses,
  teamEmails,
  dailyCheck,
  fastCheck,
  unlimitedEmails,
  categories,
  unlimitedCategories,
  directLinks,
  export,
  archive,
  whatsapp,
  manager,
}

class PlanFeature extends Equatable {
  const PlanFeature(this.type, {this.value, this.highlighted = false});

  final PlanFeatureType type;

  /// Məs. e-poçt sayı, kateqoriya sayı, dəqiqə.
  final int? value;
  final bool highlighted;

  @override
  List<Object?> get props => [type, value, highlighted];
}

class SubscriptionPlan extends Equatable {
  const SubscriptionPlan({
    required this.code,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.yearlyListPrice,
    required this.features,
    this.categoryLimit,
    this.hasWhatsapp = false,
    this.isPopular = false,
  });

  final PlanCode code;
  final double monthlyPrice;
  final double yearlyPrice;

  /// Endirimsiz illik qiymət (üstündən xətt çəkilir).
  final double yearlyListPrice;
  final List<PlanFeature> features;

  /// `null` — limitsiz.
  final int? categoryLimit;
  final bool hasWhatsapp;
  final bool isPopular;

  double price(BillingPeriod period) => period == BillingPeriod.monthly ? monthlyPrice : yearlyPrice;

  double get yearlyMonthlyEquivalent => yearlyPrice / 12;

  @override
  List<Object?> get props => [code, monthlyPrice, yearlyPrice, yearlyListPrice, features, categoryLimit, hasWhatsapp, isPopular];
}
