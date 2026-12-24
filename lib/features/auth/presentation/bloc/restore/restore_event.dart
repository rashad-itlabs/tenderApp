part of 'restore_bloc.dart';

sealed class RestoreEvent extends Equatable {
  const RestoreEvent();

  @override
  List<Object?> get props => [];
}

final class RestoreSubmitted extends RestoreEvent {
  const RestoreSubmitted();
}
