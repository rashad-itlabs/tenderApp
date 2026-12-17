import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/errors/failure.dart';
import '../../../domain/repositories/market_repository.dart';

part 'contract_prefs_event.dart';
part 'contract_prefs_state.dart';

/// "Tezliklə bitənlər"in hesabda saxlanan seçimləri: ən az məbləğ və həftəlik məktub.
class ContractPrefsBloc extends Bloc<ContractPrefsEvent, ContractPrefsState> {
  ContractPrefsBloc(this._repository) : super(const ContractPrefsState()) {
    on<ContractPrefsEvent>(
      (event, emit) => switch (event) {
        ContractMinAmountSaved(:final amount) => _onMinAmount(amount, emit),
        ContractLetterToggled(:final enabled) => _onLetter(enabled, emit),
      },
      transformer: sequential(),
    );
  }

  final MarketRepository _repository;

  Future<void> _onMinAmount(int amount, Emitter<ContractPrefsState> emit) async {
    final result = await _repository.saveMinAmount(amount);
    emit(state.copyWith(
      outcome: Notice((change: ContractPrefsChange.minAmount, failure: result.failureOrNull)),
    ));
  }

  Future<void> _onLetter(bool enabled, Emitter<ContractPrefsState> emit) async {
    // Optimistik yeniləmə.
    emit(state.copyWith(letter: enabled));
    final failure = (await _repository.setLetter(enabled: enabled)).failureOrNull;
    emit(state.copyWith(
      letter: failure == null ? enabled : !enabled,
      outcome: Notice((
        change: enabled ? ContractPrefsChange.letterOn : ContractPrefsChange.letterOff,
        failure: failure,
      )),
    ));
  }
}
