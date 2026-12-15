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

/// Kateqoriyalar başqa ekranda dəyişdi (daxili).
final class _PaymentCategoriesChanged extends PaymentEvent {
  const _PaymentCategoriesChanged();
}

/// Sifariş yaradır; ardınca bankın səhifəsi açılır.
final class PaymentSubmitted extends PaymentEvent {
  const PaymentSubmitted();
}

/// Bankın səhifəsi bağlandı.
final class PaymentCheckoutClosed extends PaymentEvent {
  const PaymentCheckoutClosed(this.result);

  final CheckoutResult result;

  @override
  List<Object?> get props => [result];
}
