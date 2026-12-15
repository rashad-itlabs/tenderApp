part of 'payments_bloc.dart';

sealed class PaymentsEvent extends Equatable {
  const PaymentsEvent();

  @override
  List<Object?> get props => [];
}

/// İlk yükləmə və yeniləmə.
final class PaymentsStarted extends PaymentsEvent {
  const PaymentsStarted({this.completer});

  final Completer<void>? completer;
}
