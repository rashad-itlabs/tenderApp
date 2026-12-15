import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/widgets/status_badge.dart';
import '../domain/entities/payment.dart';
import '../domain/entities/subscription_plan.dart';

extension PlanCodeUi on PlanCode {
  String name(AppLocalizations l10n) => switch (this) {
        PlanCode.starter => l10n.planStarter,
        PlanCode.pro => l10n.planPro,
        PlanCode.enterprise => l10n.planEnterprise,
      };

  /// "Peşəkar (Pro)"
  /// "Peşəkar (Pro)"; ad brendlə eynidirsə ("Starter"), təkrarlanmır.
  String fullName(AppLocalizations l10n) {
    final local = name(l10n);
    return local == _brand ? local : '$local ($_brand)';
  }

  String get _brand => switch (this) {
        PlanCode.starter => 'Starter',
        PlanCode.pro => 'Pro',
        PlanCode.enterprise => 'Enterprise',
      };

  String description(AppLocalizations l10n) => switch (this) {
        PlanCode.starter => l10n.planStarterDesc,
        PlanCode.pro => l10n.planProDesc,
        PlanCode.enterprise => l10n.planEnterpriseDesc,
      };
}

extension BillingPeriodUi on BillingPeriod {
  String label(AppLocalizations l10n) => this == BillingPeriod.monthly ? l10n.periodMonthly : l10n.periodYearly;

  String per(AppLocalizations l10n) => this == BillingPeriod.monthly ? l10n.perMonth : l10n.perYear;
}

extension PlanFeatureUi on PlanFeature {
  String label(AppLocalizations l10n) => switch (type) {
        PlanFeatureType.emailAddresses => l10n.featEmailAddresses(value ?? 1),
        PlanFeatureType.teamEmails => l10n.featTeamEmails(value ?? 5),
        PlanFeatureType.dailyCheck => l10n.featDailyCheck,
        PlanFeatureType.fastCheck => l10n.featFastCheck(value ?? 15),
        PlanFeatureType.unlimitedEmails => l10n.featUnlimitedEmails,
        PlanFeatureType.categories => l10n.featCategories(value ?? 1),
        PlanFeatureType.unlimitedCategories => l10n.featUnlimitedCategories,
        PlanFeatureType.directLinks => l10n.featDirectLinks,
        PlanFeatureType.export => l10n.featExport,
        PlanFeatureType.archive => l10n.featArchive,
        PlanFeatureType.whatsapp => l10n.featWhatsapp,
        PlanFeatureType.manager => l10n.featManager,
      };
}

extension SubscriptionPlanUi on SubscriptionPlan {
  /// Bildiriş kanalı xülasəsi.
  String channelLabel(AppLocalizations l10n) {
    if (hasWhatsapp) return l10n.channelEmailWhatsapp;
    final unlimited = features.any((f) => f.type == PlanFeatureType.unlimitedEmails);
    return unlimited ? l10n.channelEmailUnlimited : l10n.channelEmailOnly;
  }
}

extension PaymentMethodUi on PaymentMethod {
  String label(AppLocalizations l10n) => switch (this) {
        PaymentMethod.bankCard => l10n.methodCard,
        PaymentMethod.portmanatWallet => l10n.methodWallet,
        PaymentMethod.portmanatCode => l10n.methodCode,
      };

  String hint(AppLocalizations l10n) => switch (this) {
        PaymentMethod.bankCard => l10n.methodCardHint,
        PaymentMethod.portmanatWallet => l10n.methodWalletHint,
        PaymentMethod.portmanatCode => l10n.methodCodeHint,
      };

  IconData get icon => switch (this) {
        PaymentMethod.bankCard => Icons.credit_card_rounded,
        PaymentMethod.portmanatWallet => Icons.account_balance_wallet_outlined,
        PaymentMethod.portmanatCode => Icons.confirmation_number_outlined,
      };
}

extension PaymentStatusUi on PaymentStatus {
  String label(AppLocalizations l10n) => switch (this) {
        PaymentStatus.completed => l10n.paymentStatusCompleted,
        PaymentStatus.pending => l10n.paymentStatusPending,
        PaymentStatus.failed => l10n.paymentStatusFailed,
      };

  BadgeTone get tone => switch (this) {
        PaymentStatus.completed => BadgeTone.success,
        PaymentStatus.pending => BadgeTone.warning,
        PaymentStatus.failed => BadgeTone.danger,
      };
}
