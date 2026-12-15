import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/faq_item.dart';
import '../../domain/repositories/faq_repository.dart';

part 'faq_event.dart';
part 'faq_state.dart';

class FaqBloc extends Bloc<FaqEvent, FaqState> {
  FaqBloc(this._repository) : super(const FaqState()) {
    on<FaqStarted>(_onStarted, transformer: restartable());
    on<FaqQueryChanged>((e, emit) => emit(state.copyWith(query: e.query)));
    on<FaqTopicChanged>((e, emit) => emit(state.copyWith(topic: () => e.topic)));
    on<FaqItemToggled>(
      (e, emit) => emit(state.copyWith(expandedId: () => state.expandedId == e.id ? null : e.id)),
    );
  }

  final FaqRepository _repository;

  Future<void> _onStarted(FaqStarted event, Emitter<FaqState> emit) async {
    if (event.languageCode == state.languageCode && state.status == LoadStatus.success) return;
    emit(state.copyWith(status: LoadStatus.loading, languageCode: event.languageCode));
    final result = await _repository.getFaq(event.languageCode);
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(
          status: LoadStatus.success,
          items: value,
          expandedId: () => value.isEmpty ? null : value.first.id,
        ));
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }
}
