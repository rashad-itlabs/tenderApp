part of 'intel_detail_bloc.dart';

sealed class IntelDetailEvent<Q> extends Equatable {
  const IntelDetailEvent();

  @override
  List<Object?> get props => [];
}

/// İlk yükləmə və yeniləmə.
final class IntelDetailRefreshed<Q> extends IntelDetailEvent<Q> {
  const IntelDetailRefreshed({this.completer});

  final Completer<void>? completer;
}

final class IntelDetailQueryChanged<Q> extends IntelDetailEvent<Q> {
  const IntelDetailQueryChanged(this.query);

  final Q query;

  @override
  List<Object?> get props => [query];
}
