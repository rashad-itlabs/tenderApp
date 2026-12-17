part of 'contract_prefs_bloc.dart';

enum ContractPrefsChange { minAmount, letterOn, letterOff }

/// Əməliyyatın nəticəsi; [failure] `null`-dursa, uğurludur.
typedef ContractPrefsOutcome = ({ContractPrefsChange change, Failure? failure});

final class ContractPrefsState extends Equatable {
  const ContractPrefsState({this.letter, this.outcome});

  /// Bu ekranda dəyişdirilmiş məktub seçimi; `null` — siyahı ilə gələn qalır.
  final bool? letter;
  final Notice<ContractPrefsOutcome>? outcome;

  ContractPrefsState copyWith({bool? letter, Notice<ContractPrefsOutcome>? outcome}) =>
      ContractPrefsState(letter: letter ?? this.letter, outcome: outcome ?? this.outcome);

  @override
  List<Object?> get props => [letter, outcome];
}
