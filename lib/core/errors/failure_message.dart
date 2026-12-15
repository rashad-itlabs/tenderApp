import '../l10n/generated/app_localizations.dart';
import 'failure.dart';

extension FailureMessageX on Failure {
  String localize(AppLocalizations l10n) => switch (code) {
        FailureCode.network => l10n.commonNetworkError,
        FailureCode.invalidCredentials => l10n.errInvalidCredentials,
        FailureCode.emailTaken => l10n.errEmailTaken,
        FailureCode.voenNotFound => l10n.errVoenNotFound,
        FailureCode.otpInvalid => l10n.otpInvalid,
        FailureCode.otpExpired => l10n.otpExpired,
        FailureCode.paymentDeclined => l10n.errPaymentDeclined,
        FailureCode.server ||
        FailureCode.unauthorized ||
        FailureCode.notFound ||
        FailureCode.unknown =>
          l10n.commonError,
      };
}
