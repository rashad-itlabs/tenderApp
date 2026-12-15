part of 'onboarding_bloc.dart';

sealed class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

final class OnboardingPageChanged extends OnboardingEvent {
  const OnboardingPageChanged(this.page);

  final int page;

  @override
  List<Object?> get props => [page];
}

/// "Başlayaq", "Keç" və ya "Daxil ol" basıldıqda.
final class OnboardingFinished extends OnboardingEvent {
  const OnboardingFinished({required this.toLogin});

  /// `true` — giriş, `false` — qeydiyyat ekranına keçid.
  final bool toLogin;

  @override
  List<Object?> get props => [toLogin];
}
