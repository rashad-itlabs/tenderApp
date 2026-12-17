part of 'follows_bloc.dart';

sealed class FollowsEvent extends Equatable {
  const FollowsEvent();

  @override
  List<Object?> get props => [];
}

final class FollowsStarted extends FollowsEvent {
  const FollowsStarted();
}

final class FollowToggled extends FollowsEvent {
  const FollowToggled({required this.key, required this.name});

  final String key;
  final String name;

  @override
  List<Object?> get props => [key, name];
}

/// Hesabdan çıxanda.
final class FollowsCleared extends FollowsEvent {
  const FollowsCleared();
}
