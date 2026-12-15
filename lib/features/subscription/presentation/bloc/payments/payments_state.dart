part of 'payments_bloc.dart';

final class PaymentsState extends Equatable {
  const PaymentsState({this.status = LoadStatus.initial, this.payments = const [], this.failure});

  final LoadStatus status;

  /// Yenidən köhnəyə doğru.
  final List<Payment> payments;
  final Failure? failure;

  @override
  List<Object?> get props => [status, payments, failure];
}
