part of 'follows_bloc.dart';

/// İzləmə əməliyyatının nəticəsi; [failure] `null`-dursa, uğurludur.
typedef FollowChange = ({bool followed, Failure? failure});

final class FollowsState extends Equatable {
  const FollowsState({this.status = LoadStatus.initial, this.names = const {}, this.limit, this.change});

  final LoadStatus status;

  /// Şirkətin açarı → adı.
  final Map<String, String> names;

  /// Paketin icazə verdiyi say; `null` — limitsiz.
  final int? limit;
  final Notice<FollowChange>? change;

  bool isFollowed(String key) => names.containsKey(key);

  /// İzləmə üçün paket lazımdır.
  bool get locked => limit == 0;

  FollowsState copyWith({LoadStatus? status, Map<String, String>? names, Notice<FollowChange>? change}) => FollowsState(
        status: status ?? this.status,
        names: names ?? this.names,
        limit: limit,
        change: change ?? this.change,
      );

  @override
  List<Object?> get props => [status, names, limit, change];
}
