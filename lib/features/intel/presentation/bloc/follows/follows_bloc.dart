import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/repositories/intel_repository.dart';

part 'follows_event.dart';
part 'follows_state.dart';

/// İzlənən şirkətlər (tətbiq səviyyəsində): siyahı və profil eyni vəziyyəti göstərir.
class FollowsBloc extends Bloc<FollowsEvent, FollowsState> {
  FollowsBloc(this._repository, {Stream<void>? accessChanges}) : super(const FollowsState()) {
    on<FollowsStarted>(_onStarted, transformer: restartable());
    on<FollowToggled>(_onToggled, transformer: sequential());
    on<FollowsCleared>((e, emit) {
      _session++;
      emit(const FollowsState());
    });
    // Limit paketdən asılıdır.
    _accessChanges = accessChanges?.listen((_) => add(const FollowsStarted()));
  }

  final IntelRepository _repository;
  late final StreamSubscription<void>? _accessChanges;

  /// Hesabdan çıxandan sonra gələn cavab yeni sessiyaya düşməsin deyə.
  int _session = 0;

  Future<void> _onStarted(FollowsStarted event, Emitter<FollowsState> emit) async {
    final session = _session;
    final result = await _repository.getFollows();
    if (session != _session || emit.isDone) return;
    emit(switch (result) {
      Ok(:final value) => FollowsState(status: LoadStatus.success, names: value.names, limit: value.limit),
      Err() => state.copyWith(status: state.status == LoadStatus.success ? null : LoadStatus.failure),
    });
  }

  Future<void> _onToggled(FollowToggled event, Emitter<FollowsState> emit) async {
    final session = _session;
    final follow = !state.isFollowed(event.key);

    // Optimistik yeniləmə.
    emit(state.copyWith(names: _with(event, followed: follow)));
    final result = await _repository.setFollowed(event.key, followed: follow);
    if (session != _session) return;
    emit(switch (result) {
      Ok() => state.copyWith(change: Notice((followed: follow, failure: null))),
      Err(:final failure) => state.copyWith(
          names: _with(event, followed: !follow),
          change: Notice((followed: !follow, failure: failure)),
        ),
    });
  }

  Map<String, String> _with(FollowToggled event, {required bool followed}) =>
      followed ? {...state.names, event.key: event.name} : ({...state.names}..remove(event.key));

  @override
  Future<void> close() async {
    await _accessChanges?.cancel();
    return super.close();
  }
}
