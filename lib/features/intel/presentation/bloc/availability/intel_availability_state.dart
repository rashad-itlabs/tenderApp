part of 'intel_availability_bloc.dart';

final class IntelAvailabilityState extends Equatable {
  const IntelAvailabilityState({this.sections = const MarketSections()});

  final MarketSections sections;

  /// "Analitika" alt menyuda durur.
  bool get enabled => sections.intel;

  @override
  List<Object?> get props => [sections];
}
