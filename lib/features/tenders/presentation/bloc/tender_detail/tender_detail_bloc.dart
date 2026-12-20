import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/help_request.dart';
import '../../../domain/entities/tender.dart';
import '../../../domain/repositories/tender_repository.dart';

part 'tender_detail_event.dart';
part 'tender_detail_state.dart';

class TenderDetailBloc extends Bloc<TenderDetailEvent, TenderDetailState> {
  TenderDetailBloc(this._repository, this.tenderId) : super(const TenderDetailState()) {
    on<TenderDetailStarted>(_onStarted, transformer: restartable());
    on<TenderDetailFollowToggled>(_onFollowToggled, transformer: droppable());
    on<TenderDetailSavedChanged>((e, emit) => emit(state.copyWith(followed: e.saved)));
    on<TenderDetailHelpRequested>(_onHelpRequested, transformer: droppable());
    on<TenderDetailContactsRequested>(_onContactsRequested, transformer: droppable());
  }

  final TenderRepository _repository;
  final String tenderId;

  Future<void> _onStarted(TenderDetailStarted event, Emitter<TenderDetailState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading));
    switch (await _repository.getTender(tenderId)) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.success, tender: value, followed: value.reminderOn));
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> _onFollowToggled(TenderDetailFollowToggled event, Emitter<TenderDetailState> emit) async {
    final tender = state.tender;
    if (tender == null) return;
    final next = !state.followed;
    emit(state.copyWith(followed: next));
    final result = await _repository.setReminder(tender.id, on: next);
    switch (result) {
      case Ok():
        emit(state.copyWith(followNotice: Notice(next)));
      case Err(:final failure):
        emit(state.copyWith(followed: !next, actionFailure: Notice(failure)));
    }
  }

  Future<void> _onContactsRequested(TenderDetailContactsRequested event, Emitter<TenderDetailState> emit) async {
    final tender = state.tender;
    if (tender == null || state.contacts is ContactsOpened) return;
    emit(state.copyWith(contactsStatus: FormStatus.submitting));
    switch (await _repository.openContacts(tender.id)) {
      case Ok(:final value):
        emit(state.copyWith(contactsStatus: FormStatus.success, contacts: value));
      case Err(:final failure):
        emit(state.copyWith(contactsStatus: FormStatus.failure, actionFailure: Notice(failure)));
    }
  }

  Future<void> _onHelpRequested(TenderDetailHelpRequested event, Emitter<TenderDetailState> emit) async {
    emit(state.copyWith(helpStatus: FormStatus.submitting));
    switch (await _repository.requestHelp(event.request)) {
      case Ok():
        emit(state.copyWith(helpStatus: FormStatus.success, helpSent: Notice(null)));
      case Err(:final failure):
        emit(state.copyWith(helpStatus: FormStatus.failure, actionFailure: Notice(failure)));
    }
  }
}
