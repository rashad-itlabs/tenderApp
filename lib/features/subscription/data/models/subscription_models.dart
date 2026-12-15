import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_plan.dart';

class PlanModel {
  const PlanModel({
    required this.code,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.yearlyListPrice,
    required this.features,
    this.categoryLimit,
    this.whatsapp = false,
    this.popular = false,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) => PlanModel(
        code: json['code'] as String,
        monthlyPrice: (json['monthly_price'] as num).toDouble(),
        yearlyPrice: (json['yearly_price'] as num).toDouble(),
        yearlyListPrice: (json['yearly_list_price'] as num).toDouble(),
        categoryLimit: (json['category_limit'] as num?)?.toInt(),
        whatsapp: json['whatsapp'] as bool? ?? false,
        popular: json['popular'] as bool? ?? false,
        features: (json['features'] as List<dynamic>).cast<Map<String, dynamic>>(),
      );

  final String code;
  final double monthlyPrice;
  final double yearlyPrice;
  final double yearlyListPrice;
  final int? categoryLimit;
  final bool whatsapp;
  final bool popular;

  /// `[{type: 'fastCheck', value: 15, highlighted: true}, ...]`
  final List<Map<String, dynamic>> features;

  Map<String, dynamic> toJson() => {
        'code': code,
        'monthly_price': monthlyPrice,
        'yearly_price': yearlyPrice,
        'yearly_list_price': yearlyListPrice,
        'category_limit': categoryLimit,
        'whatsapp': whatsapp,
        'popular': popular,
        'features': features,
      };

  SubscriptionPlan toEntity() => SubscriptionPlan(
        code: PlanCode.fromKey(code),
        monthlyPrice: monthlyPrice,
        yearlyPrice: yearlyPrice,
        yearlyListPrice: yearlyListPrice,
        categoryLimit: categoryLimit,
        hasWhatsapp: whatsapp,
        isPopular: popular,
        features: [
          for (final f in features)
            if (PlanFeatureType.fromKey(f['type'] as String) case final type?)
              PlanFeature(type, value: (f['value'] as num?)?.toInt(), highlighted: f['highlighted'] as bool? ?? false),
        ],
      );
}

class SubscriptionModel {
  const SubscriptionModel({
    required this.plan,
    required this.period,
    required this.startedAt,
    required this.expiresAt,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) => SubscriptionModel(
        plan: PlanModel.fromJson(json['plan'] as Map<String, dynamic>),
        period: json['period'] as String,
        startedAt: DateTime.parse(json['started_at'] as String),
        expiresAt: DateTime.parse(json['expires_at'] as String),
      );

  final PlanModel plan;
  final String period;
  final DateTime startedAt;
  final DateTime expiresAt;

  Map<String, dynamic> toJson() => {
        'plan': plan.toJson(),
        'period': period,
        'started_at': startedAt.toIso8601String(),
        'expires_at': expiresAt.toIso8601String(),
      };

  Subscription toEntity() => Subscription(
        plan: plan.toEntity(),
        period: period == 'yearly' ? BillingPeriod.yearly : BillingPeriod.monthly,
        startedAt: startedAt,
        expiresAt: expiresAt,
      );
}
