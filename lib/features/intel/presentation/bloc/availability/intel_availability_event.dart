part of 'intel_availability_bloc.dart';

sealed class IntelAvailabilityEvent extends Equatable {
  const IntelAvailabilityEvent();

  @override
  List<Object?> get props => [];
}

final class IntelAvailabilityRequested extends IntelAvailabilityEvent {
  const IntelAvailabilityRequested();
}

/// Hesabdan çıxanda.
final class IntelAvailabilityCleared extends IntelAvailabilityEvent {
  const IntelAvailabilityCleared();
}
