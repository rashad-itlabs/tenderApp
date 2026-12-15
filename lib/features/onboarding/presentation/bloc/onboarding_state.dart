part of 'onboarding_bloc.dart';

enum OnboardingExit { login, register }

final class OnboardingState extends Equatable {
  const OnboardingState({this.page = 0, this.exit});

  static const pageCount = 3;

  final int page;

  /// Doldurulduqda ekran müvafiq səhifəyə keçir.
  final OnboardingExit? exit;

  bool get isLast => page == pageCount - 1;

  OnboardingState copyWith({int? page, OnboardingExit? exit}) =>
      OnboardingState(page: page ?? this.page, exit: exit ?? this.exit);

  @override
  List<Object?> get props => [page, exit];
}
