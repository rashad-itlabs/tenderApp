part of 'intel_availability_bloc.dart';

final class IntelAvailabilityState extends Equatable {
  const IntelAvailabilityState({this.enabled = false});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}
