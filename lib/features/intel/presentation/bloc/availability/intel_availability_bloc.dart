import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/result/result.dart';
import '../../../domain/entities/intel.dart';
import '../../../domain/repositories/intel_repository.dart';

part 'intel_availability_event.dart';
part 'intel_availability_state.dart';

/// Bu hesab üçün hansı bazar bölmələri açıqdır (tətbiq səviyyəsində): alt menyu, ana səhifədəki
/// zəng və kabinet buna baxır. İlk dəyər son məlum cavabdır ki, menyu açılışda dəyişməsin.
class IntelAvailabilityBloc extends Bloc<IntelAvailabilityEvent, IntelAvailabilityState> {
  IntelAvailabilityBloc(this._repository, {Stream<void>? accessChanges})
      : super(IntelAvailabilityState(sections: _repository.lastKnownSections)) {
    // Bir növbə: hesabdan çıxış gedən sorğunun cavabını ləğv edir.
    on<IntelAvailabilityEvent>(
      (event, emit) => switch (event) {
        IntelAvailabilityRequested() => _onRequested(emit),
        IntelAvailabilityCleared() => _onCleared(emit),
      },
      transformer: restartable(),
    );
    _accessChanges = accessChanges?.listen((_) => add(const IntelAvailabilityRequested()));
  }

  final IntelRepository _repository;
  late final StreamSubscription<void>? _accessChanges;

  Future<void> _onRequested(Emitter<IntelAvailabilityState> emit) async {
    // Cavab alınmasa, əvvəlki vəziyyət qalır.
    if (await _repository.getSections() case Ok(:final value)) emit(IntelAvailabilityState(sections: value));
  }

  Future<void> _onCleared(Emitter<IntelAvailabilityState> emit) async {
    emit(const IntelAvailabilityState());
    await _repository.forgetSections();
  }

  @override
  Future<void> close() async {
    await _accessChanges?.cancel();
    return super.close();
  }
}
