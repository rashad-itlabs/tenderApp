import '../../../core/utils/json_x.dart';
import '../../../core/utils/server_time.dart';
import '../../auth/data/models/user_model.dart';
import '../../intel/domain/entities/intel.dart';
import '../../subscription/data/models/payment_models.dart';
import '../../subscription/data/models/subscription_models.dart';
import '../../subscription/domain/entities/plan_terms.dart';
import '../../tenders/data/models/category_names.dart';
import '../../tenders/domain/entities/tender_category.dart';

/// `GET /api/mobile/account`: şəxsi kabinetin bütün məlumatı bir cavabda.
class AccountModel {
  const AccountModel({
    required this.user,
    required this.plans,
    required this.watched,
    required this.categoryCounts,
    required this.payments,
    this.sections = const MarketSections(),
    this.approvedAt,
    this.subscription,
    this.categoryLimit,
    this.terms = const PlanTerms(),
    this.canDelete = false,
  });

  factory AccountModel.fromJson(Json json) {
    final user = json.object('user') ?? const {};
    final plan = json.object('plan') ?? const {};
    final plans = PlanModel.listFromJson(json.object('plans') ?? const {});
    final counts = json.object('category_counts') ?? const {};
    return AccountModel(
      user: UserModel.fromJson(user),
      approvedAt: ServerTime.utc(user['approved_at']),
      plans: plans,
      subscription: switch (json.object('subscription')) {
        final subscription? => SubscriptionModel.fromAccount(subscription, plan: plan, plans: plans),
        null => null,
      },
      watched: (json['categories'] as List<dynamic>? ?? const []).map(CategoryNames.tryParse).nonNulls.toSet(),
      categoryLimit: plan.integer('max_categories'),
      terms: PlanTermsModel.fromAccount(json),
      categoryCounts: {
        for (final code in CategoryCode.values) code: counts.integer(code.apiName) ?? 0,
      },
      payments: json.objects('payments').map(PaymentModel.fromJson).toList(),
      sections: switch (json.object('features')) {
        // Köhnə serverdə yeni bölmələrin adı yoxdur: onda bağlı sayılır.
        final features? => MarketSections(
            intel: features.flag('intel'),
            plans: features.flag('purchase_plans'),
            contracts: features.flag('contracts'),
            contacts: features.flag('contacts'),
          ),
        null => const MarketSections(),
      },
      canDelete: json.object('features')?.flag('account_delete') ?? false,
    );
  }

  final UserModel user;

  /// Hesabı əməkdaşın təsdiqlədiyi vaxt.
  final DateTime? approvedAt;
  final List<PlanModel> plans;

  /// `null` — aktiv abunəlik yoxdur.
  final SubscriptionModel? subscription;
  final Set<CategoryCode> watched;

  /// Neçə kateqoriya seçmək olar; `null` — limitsiz.
  final int? categoryLimit;
  final Map<CategoryCode, int> categoryCounts;

  /// Son 10 ödəniş, yenidən köhnəyə.
  final List<PaymentModel> payments;

  /// Bu hesab üçün açıq olan bazar bölmələri.
  final MarketSections sections;

  /// Komanda üzvüdürmü və indi ödənilən paket nə vaxt bitəcək.
  final PlanTerms terms;

  /// Hesabı tətbiqdən silmək olar (`features.account_delete`).
  final bool canDelete;
}
