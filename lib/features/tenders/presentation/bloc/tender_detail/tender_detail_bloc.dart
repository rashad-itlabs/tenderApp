import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/tender.dart';
import '../../../domain/repositories/tender_repository.dart';

part 'tender_detail_event.dart';
part 'tender_detail_state.dart';

class TenderDetailBloc extends Bloc<TenderDetailEvent, TenderDetailState> {
  TenderDetailBloc(this._repository, this.tenderId) : super(const TenderDetailState()) {
    on<TenderDetailStarted>(_onStarted, transformer: restartable());
    on<TenderDetailFollowToggled>(_onFollowToggled, transformer: droppable());
  }

  final TenderRepository _repository;
  final String tenderId;

  Future<void> _onStarted(TenderDetailStarted event, Emitter<TenderDetailState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading));
    final (tender, followed) = await (_repository.getTender(tenderId), _repository.isFollowed(tenderId)).wait;
    switch (tender) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.success, tender: value, followed: followed.valueOrNull ?? false));
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> _onFollowToggled(TenderDetailFollowToggled event, Emitter<TenderDetailState> emit) async {
    final next = !state.followed;
    emit(state.copyWith(followed: next));
    final result = await _repository.setFollowed(tenderId, followed: next);
    switch (result) {
      case Ok():
        emit(state.copyWith(followNotice: Notice(next)));
      case Err(:final failure):
        emit(state.copyWith(followed: !next, actionFailure: Notice(failure)));
    }
  }
}
