part of 'plan_follows_bloc.dart';

sealed class PlanFollowsEvent extends Equatable {
  const PlanFollowsEvent();

  @override
  List<Object?> get props => [];
}

/// Siyahı ilə birlikdə gələn say.
final class PlanFollowsCounted extends PlanFollowsEvent {
  const PlanFollowsCounted(this.count);

  final int count;

  @override
  List<Object?> get props => [count];
}

final class PlanFollowToggled extends PlanFollowsEvent {
  const PlanFollowToggled(this.line);

  final PlanLine line;

  @override
  List<Object?> get props => [line];
}
