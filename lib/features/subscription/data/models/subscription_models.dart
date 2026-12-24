import '../../../../core/utils/json_x.dart';
import '../../../../core/utils/server_time.dart';
import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/entities/plan_terms.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/subscription_plan.dart';

class PlanModel {
  const PlanModel({
    required this.code,
    required this.monthlyPrice,
    required this.yearlyPrice,
    required this.yearlyListPrice,
    this.categoryLimit,
  });

  /// Korporativ paketində komanda: rəhbər daxil nəfər sayı. API-də yoxdur.
  static const teamSeats = 5;

  factory PlanModel.fromJson(PlanCode code, Json json) {
    final monthly = json.number('monthly_price') ?? 0;
    return PlanModel(
      code: code,
      monthlyPrice: monthly,
      yearlyPrice: json.number('yearly_price') ?? 0,
      yearlyListPrice: json.number('yearly_regular') ?? monthly * 12,
      categoryLimit: json.integer('max_categories'),
    );
  }

  /// Serverin cavabı: `{starter: {...}, pro: {...}, enterprise: {...}}`.
  static List<PlanModel> listFromJson(Json json) => [
        for (final code in PlanCode.values)
          if (json.object(code.name) case final plan?) PlanModel.fromJson(code, plan),
      ];

  final PlanCode code;
  final double monthlyPrice;
  final double yearlyPrice;
  final double yearlyListPrice;

  /// `null` — limitsiz.
  final int? categoryLimit;

  /// Qiymət və limitlər serverdəndir; üstünlüklərin siyahısı API-də yoxdur, saytdakı kimidir.
  List<PlanFeature> get _features => switch (code) {
        PlanCode.starter => [
            _letters,
            const PlanFeature(PlanFeatureType.allFields),
            const PlanFeature(PlanFeatureType.filesFromPro, included: false),
          ],
        PlanCode.pro => [
            _letters,
            const PlanFeature(PlanFeatureType.allFields),
            const PlanFeature(PlanFeatureType.files),
          ],
        PlanCode.enterprise => [
            _letters,
            const PlanFeature(PlanFeatureType.allFields),
            const PlanFeature(PlanFeatureType.files),
            const PlanFeature(PlanFeatureType.team, value: teamSeats),
          ],
      };

  /// Məktub sahələri: limit yoxdursa, bütün sahələr.
  PlanFeature get _letters => categoryLimit == null
      ? PlanFeature(PlanFeatureType.lettersAll, value: CategoryCode.values.length, highlighted: true)
      : PlanFeature(PlanFeatureType.letters, value: categoryLimit, highlighted: true);

  SubscriptionPlan toEntity() => SubscriptionPlan(
        code: code,
        monthlyPrice: monthlyPrice,
        yearlyPrice: yearlyPrice,
        yearlyListPrice: yearlyListPrice,
        categoryLimit: categoryLimit,
        isAdvised: code == PlanCode.pro,
        features: _features,
      );
}

class SubscriptionModel {
  const SubscriptionModel({
    required this.plan,
    required this.period,
    required this.startedAt,
    required this.expiresAt,
    this.trial = false,
  });

  /// Aktiv abunəlik. Paketin kodu və dövrü cavabın `plan` hissəsindədir.
  static SubscriptionModel? fromAccount(Json json, {required Json plan, required List<PlanModel> plans}) {
    final code = PlanCode.fromKey(plan.text('key') ?? '');
    final model = plans.where((p) => p.code == code).firstOrNull;
    final expiresAt = ServerTime.baku(json['end_date']);
    if (model == null || expiresAt == null) return null;
    final period = BillingPeriod.fromKey(plan.text('cycle'));
    return SubscriptionModel(
      plan: model,
      period: period,
      startedAt: ServerTime.baku(json['start_date']) ?? expiresAt.subtract(period.length),
      expiresAt: expiresAt,
      // Pulsuz günləri paketin adından yox, bu sahədən tanıyırıq: adın mətni dəyişə bilər.
      trial: json.flag('trial'),
    );
  }

  final PlanModel plan;
  final BillingPeriod period;
  final DateTime startedAt;
  final DateTime expiresAt;
  final bool trial;

  Subscription toEntity() => Subscription(
        plan: plan.toEntity(),
        period: period,
        startedAt: startedAt,
        expiresAt: expiresAt,
        isTrial: trial,
      );
}

/// `GET /api/mobile/account`: `team_member`, `days_kept`, `days_kept_paid`.
abstract final class PlanTermsModel {
  static PlanTerms fromAccount(Json json) {
    final free = json.object('days_kept') ?? const {};
    final paid = json.object('days_kept_paid') ?? const {};
    return PlanTerms(
      teamMember: json.flag('team_member'),
      free: {
        for (final period in BillingPeriod.values)
          if (_end(free[period.name]) case final end?) period: KeptDays(how: KeptHow.free, end: end),
      },
      paid: {
        for (final code in PlanCode.values)
          if (paid.object(code.name) case final byPeriod?)
            code: {
              for (final period in BillingPeriod.values)
                if (byPeriod.object(period.name) case final kept?) period: ?_paid(kept),
            },
      },
    );
  }

  static KeptDays? _paid(Json json) {
    final end = _end(json['end']);
    if (end == null) return null;
    final money = json.text('how') == 'money';
    final from = json.text('from');
    return KeptDays(
      how: money ? KeptHow.money : KeptHow.same,
      end: end,
      from: from == null ? null : PlanCode.fromKey(from),
      left: json.integer('left') ?? 0,
      days: json.integer('days') ?? 0,
    );
  }

  /// "26.01.2027 14:00" (Bakı vaxtı).
  static DateTime? _end(Object? raw) {
    final match = RegExp(r'^(\d{2})\.(\d{2})\.(\d{4})(?: (\d{2}):(\d{2}))?').firstMatch(raw?.toString().trim() ?? '');
    if (match == null) return null;
    return ServerTime.baku('${match[3]}-${match[2]}-${match[1]} ${match[4] ?? '00'}:${match[5] ?? '00'}');
  }
}
