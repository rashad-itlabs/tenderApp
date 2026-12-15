import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/tender.dart';
import '../../../domain/repositories/tender_repository.dart';

part 'saved_tenders_event.dart';
part 'saved_tenders_state.dart';

/// Seçilmiş tenderlər (tətbiq səviyyəsində): bütün kartlardakı əlfəcin bu vəziyyəti göstərir.
class SavedTendersBloc extends Bloc<SavedTendersEvent, SavedTendersState> {
  SavedTendersBloc(this._repository, {Stream<void>? accessChanges}) : super(const SavedTendersState()) {
    on<SavedTendersStarted>(_onLoad, transformer: restartable());
    on<SavedTenderToggled>(_onToggled);
    on<SavedTendersCleared>((e, emit) => emit(const SavedTendersState()));
    _accessChanges = accessChanges?.listen((_) => add(const SavedTendersStarted()));
  }

  final TenderRepository _repository;
  late final StreamSubscription<void>? _accessChanges;

  Future<void> _onLoad(SavedTendersStarted event, Emitter<SavedTendersState> emit) async {
    if (state.tenders.isEmpty) emit(state.copyWith(status: LoadStatus.loading));
    final (ids, tenders) = await (_repository.getSavedIds(), _repository.getSavedTenders()).wait;
    switch (tenders) {
      case Ok(:final value):
        emit(SavedTendersState(
          status: LoadStatus.success,
          ids: ids.valueOrNull ?? value.map((t) => t.id).toSet(),
          tenders: value,
        ));
      case Err(:final failure):
        // Paket bitibsə, siyahı bağlanır, amma seçilmişlərin özü itmir.
        final locked = failure.code == FailureCode.subscriptionRequired;
        emit(state.copyWith(
          status: LoadStatus.failure,
          ids: ids.valueOrNull,
          tenders: locked ? const [] : null,
          failure: failure,
        ));
    }
    event.completer?.complete();
  }

  Future<void> _onToggled(SavedTenderToggled event, Emitter<SavedTendersState> emit) async {
    final tender = event.tender;
    final save = !state.ids.contains(tender.id);
    final before = state;

    // Optimistik yeniləmə.
    emit(state.copyWith(
      ids: save ? {...state.ids, tender.id} : ({...state.ids}..remove(tender.id)),
      tenders: save ? [tender, ...state.tenders] : state.tenders.where((t) => t.id != tender.id).toList(),
    ));

    final result = await _repository.setSaved(tender.id, saved: save);
    if (result case Err(:final failure)) {
      emit(before.copyWith(actionFailure: Notice(failure)));
    }
  }

  @override
  Future<void> close() async {
    await _accessChanges?.cancel();
    return super.close();
  }
}
