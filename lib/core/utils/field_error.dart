import '../l10n/generated/app_localizations.dart';

/// Form sahəsinin xətası. Bloc yalnız kodu saxlayır, mətni UI lokallaşdırır.
enum FieldError {
  required,
  email,
  passwordShort,
  fullName,
  voen,
  voenNotChecked,
  voenNotFound,
  phone,
  cardNumber,
  cardExpiry,
  cvv;

  String message(AppLocalizations l10n) => switch (this) {
        FieldError.required => l10n.errRequired,
        FieldError.email => l10n.errEmailInvalid,
        FieldError.passwordShort => l10n.errPasswordShort,
        FieldError.fullName => l10n.errFullName,
        FieldError.voen => l10n.errVoenInvalid,
        FieldError.voenNotChecked => l10n.errVoenNotChecked,
        FieldError.voenNotFound => l10n.errVoenNotFound,
        FieldError.phone => l10n.errPhoneInvalid,
        FieldError.cardNumber => l10n.errCardNumber,
        FieldError.cardExpiry => l10n.errCardExpiry,
        FieldError.cvv => l10n.errCardCvv,
      };
}

extension FieldErrorMessageX on FieldError? {
  /// Yalnız göstərilməli olduqda mətni qaytarır.
  String? text(AppLocalizations l10n, {required bool visible}) => visible ? this?.message(l10n) : null;
}
