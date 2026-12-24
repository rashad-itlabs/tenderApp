import '../l10n/generated/app_localizations.dart';
import 'failure.dart';

extension FailureMessageX on Failure {
  String localize(AppLocalizations l10n) => switch (code) {
        FailureCode.network => l10n.commonNetworkError,
        FailureCode.invalidCredentials => l10n.errInvalidCredentials,
        FailureCode.voenNotFound => l10n.errVoenNotFound,
        FailureCode.otpInvalid => l10n.otpInvalid,
        FailureCode.otpExpired => l10n.otpExpired,
        FailureCode.otpAttempts => l10n.otpAttempts,
        FailureCode.paymentDeclined => l10n.errPaymentDeclined,
        FailureCode.subscriptionRequired => l10n.errSubscriptionRequired,
        FailureCode.unauthorized => l10n.errSessionExpired,
        FailureCode.pendingApproval => l10n.approvalPendingBody,
        // Səbəbi yalnız server bilir, onun mətni göstərilir.
        FailureCode.rejected ||
        FailureCode.rateLimited ||
        FailureCode.server ||
        FailureCode.pendingDeletion =>
          message ?? l10n.commonError,
        FailureCode.verificationRequired || FailureCode.notFound || FailureCode.unknown => l10n.commonError,
      };
}
