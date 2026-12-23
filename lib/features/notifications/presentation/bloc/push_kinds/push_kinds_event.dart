part of 'push_kinds_bloc.dart';

sealed class PushKindsEvent extends Equatable {
  const PushKindsEvent();

  @override
  List<Object?> get props => [];
}

final class PushKindsStarted extends PushKindsEvent {
  const PushKindsStarted();
}

final class PushKindToggled extends PushKindsEvent {
  const PushKindToggled(this.kind, {required this.on});

  final String kind;
  final bool on;

  @override
  List<Object?> get props => [kind, on];
}
