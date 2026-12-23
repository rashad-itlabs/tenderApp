import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/push_kind.dart';
import '../../../domain/repositories/notification_repository.dart';

part 'push_kinds_event.dart';
part 'push_kinds_state.dart';

/// Push bildirişlərinin növləri: hansının telefona gəlməsini müştəri seçir.
class PushKindsBloc extends Bloc<PushKindsEvent, PushKindsState> {
  PushKindsBloc(this._repository) : super(const PushKindsState()) {
    on<PushKindsStarted>(_onStarted, transformer: restartable());
    on<PushKindToggled>(_onToggled, transformer: sequential());
  }

  final NotificationRepository _repository;

  Future<void> _onStarted(PushKindsStarted event, Emitter<PushKindsState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading));
    switch (await _repository.getKinds()) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.success, kinds: value));
      case Err(:final failure):
        emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> _onToggled(PushKindToggled event, Emitter<PushKindsState> emit) async {
    final before = state.kinds;
    // Optimistik yeniləmə.
    emit(state.copyWith(kinds: [for (final k in before) k.kind == event.kind ? k.copyWith(on: event.on) : k]));
    switch (await _repository.setKind(event.kind, on: event.on)) {
      case Ok(:final value):
        emit(state.copyWith(kinds: value));
      case Err(:final failure):
        emit(state.copyWith(kinds: before, saveFailure: Notice(failure)));
    }
  }
}
