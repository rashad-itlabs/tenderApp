part of 'payment_bloc.dart';

sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

final class PaymentStarted extends PaymentEvent {
  const PaymentStarted();
}

final class PaymentMethodChanged extends PaymentEvent {
  const PaymentMethodChanged(this.method);

  final PaymentMethod method;

  @override
  List<Object?> get props => [method];
}

final class PaymentCardNumberChanged extends PaymentEvent {
  const PaymentCardNumberChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

/// "MM / YY" formatında.
final class PaymentExpiryChanged extends PaymentEvent {
  const PaymentExpiryChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class PaymentCvvChanged extends PaymentEvent {
  const PaymentCvvChanged(this.value);

  final String value;

  @override
  List<Object?> get props => [value];
}

final class PaymentSubmitted extends PaymentEvent {
  const PaymentSubmitted();
}
