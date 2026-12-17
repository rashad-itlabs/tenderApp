part of 'contract_prefs_bloc.dart';

sealed class ContractPrefsEvent extends Equatable {
  const ContractPrefsEvent();

  @override
  List<Object?> get props => [];
}

final class ContractMinAmountSaved extends ContractPrefsEvent {
  const ContractMinAmountSaved(this.amount);

  final int amount;

  @override
  List<Object?> get props => [amount];
}

final class ContractLetterToggled extends ContractPrefsEvent {
  const ContractLetterToggled({required this.enabled});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}
