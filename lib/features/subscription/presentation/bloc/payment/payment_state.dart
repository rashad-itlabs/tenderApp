part of 'payment_bloc.dart';

enum PaymentOutcome { paid, invoiceSent }

final class PaymentState extends Equatable {
  const PaymentState({
    required this.planCode,
    required this.period,
    this.status = LoadStatus.initial,
    this.plan,
    this.watched = const [],
    this.method = PaymentMethod.card,
    this.cardNumber = '',
    this.expiry = '',
    this.cvv = '',
    this.showErrors = false,
    this.submitStatus = FormStatus.initial,
    this.failure,
    this.actionFailure,
    this.outcome,
  });

  final PlanCode planCode;
  final BillingPeriod period;
  final LoadStatus status;
  final SubscriptionPlan? plan;
  final List<CategoryCode> watched;
  final PaymentMethod method;

  /// Yalnız rəqəmlər.
  final String cardNumber;
  final String expiry;
  final String cvv;
  final bool showErrors;
  final FormStatus submitStatus;
  final Failure? failure;
  final Notice<Failure>? actionFailure;
  final PaymentOutcome? outcome;

  double get amount => plan?.price(period) ?? 0;

  FieldError? get cardNumberError {
    if (cardNumber.isEmpty) return FieldError.required;
    if (!Validators.cardNumber(cardNumber)) return FieldError.cardNumber;
    return null;
  }

  FieldError? get expiryError {
    if (expiry.trim().isEmpty) return FieldError.required;
    if (!Validators.cardExpiry(expiry)) return FieldError.cardExpiry;
    return null;
  }

  FieldError? get cvvError {
    if (cvv.isEmpty) return FieldError.required;
    if (!Validators.cvv(cvv)) return FieldError.cvv;
    return null;
  }

  bool get isCardValid => cardNumberError == null && expiryError == null && cvvError == null;

  PaymentState copyWith({
    LoadStatus? status,
    SubscriptionPlan? plan,
    List<CategoryCode>? watched,
    PaymentMethod? method,
    String? cardNumber,
    String? expiry,
    String? cvv,
    bool? showErrors,
    FormStatus? submitStatus,
    Failure? failure,
    Notice<Failure>? actionFailure,
    PaymentOutcome? outcome,
  }) {
    return PaymentState(
      planCode: planCode,
      period: period,
      status: status ?? this.status,
      plan: plan ?? this.plan,
      watched: watched ?? this.watched,
      method: method ?? this.method,
      cardNumber: cardNumber ?? this.cardNumber,
      expiry: expiry ?? this.expiry,
      cvv: cvv ?? this.cvv,
      showErrors: showErrors ?? this.showErrors,
      submitStatus: submitStatus ?? this.submitStatus,
      failure: failure ?? this.failure,
      actionFailure: actionFailure ?? this.actionFailure,
      outcome: outcome ?? this.outcome,
    );
  }

  @override
  List<Object?> get props => [
        planCode,
        period,
        status,
        plan,
        watched,
        method,
        cardNumber,
        expiry,
        cvv,
        showErrors,
        submitStatus,
        failure,
        actionFailure,
        outcome,
      ];
}
