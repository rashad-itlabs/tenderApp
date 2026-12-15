part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// İstifadəçinin öz ünvanına yoxlama məktubu.
final class ProfileTestEmailRequested extends ProfileEvent {
  const ProfileTestEmailRequested();
}

/// İlk yükləmə və yeniləmə.
final class ProfileStarted extends ProfileEvent {
  const ProfileStarted({this.completer});

  final Completer<void>? completer;
}
