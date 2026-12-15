part of 'splash_bloc.dart';

enum SplashDestination { onboarding, login, home }

final class SplashState extends Equatable {
  const SplashState({this.destination});

  /// `null` — hələ yüklənir.
  final SplashDestination? destination;

  @override
  List<Object?> get props => [destination];
}
