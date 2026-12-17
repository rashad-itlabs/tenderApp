part of 'plan_follows_bloc.dart';

/// İzləmə əməliyyatının nəticəsi; [failure] `null`-dursa, uğurludur.
typedef PlanFollowChange = ({bool followed, Failure? failure});

final class PlanFollowsState extends Equatable {
  const PlanFollowsState({this.changed = const {}, this.count = 0, this.change});

  /// Bu ekranda dəyişdirilmiş sətirlər: id → izlənirmi.
  final Map<int, bool> changed;

  /// Hesabın izlədiyi bütün satınalmalar.
  final int count;
  final Notice<PlanFollowChange>? change;

  bool isFollowed(PlanLine line) => changed[line.id] ?? line.followed;

  PlanFollowsState withFollowed(int id, {required bool followed}) => PlanFollowsState(
        changed: {...changed, id: followed},
        count: count + (followed ? 1 : -1),
        change: change,
      );

  PlanFollowsState copyWith({int? count, Notice<PlanFollowChange>? change}) =>
      PlanFollowsState(changed: changed, count: count ?? this.count, change: change ?? this.change);

  @override
  List<Object?> get props => [changed, count, change];
}
