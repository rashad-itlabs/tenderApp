import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/repositories/auth_repository.dart';

part 'restore_event.dart';
part 'restore_state.dart';

/// Silinmiş hesabın bərpası. Uğurlu bərpadan sonra sessiyanı [AuthBloc] alır, router ana səhifəyə keçirir.
class RestoreBloc extends Bloc<RestoreEvent, RestoreState> {
  RestoreBloc(this._repository) : super(const RestoreState()) {
    on<RestoreSubmitted>(_onSubmitted, transformer: droppable());
  }

  final AuthRepository _repository;

  Future<void> _onSubmitted(RestoreSubmitted event, Emitter<RestoreState> emit) async {
    emit(const RestoreState(status: FormStatus.submitting));
    switch (await _repository.restoreAccount()) {
      case Ok(:final value):
        emit(RestoreState(status: FormStatus.success, restored: Notice(value)));
      case Err(:final failure):
        emit(RestoreState(status: FormStatus.failure, failure: Notice(failure)));
    }
  }
}
