part of 'push_kinds_bloc.dart';

final class PushKindsState extends Equatable {
  const PushKindsState({this.status = LoadStatus.initial, this.kinds = const [], this.failure, this.saveFailure});

  final LoadStatus status;
  final List<PushKind> kinds;
  final Failure? failure;

  /// Seçim saxlanmadı: dəyişiklik geri qaytarılıb.
  final Notice<Failure>? saveFailure;

  /// Server push-ları hələ açmayıb.
  bool get unavailable => status == LoadStatus.failure && failure?.code == FailureCode.notFound;

  PushKindsState copyWith({
    LoadStatus? status,
    List<PushKind>? kinds,
    Failure? failure,
    Notice<Failure>? saveFailure,
  }) {
    return PushKindsState(
      status: status ?? this.status,
      kinds: kinds ?? this.kinds,
      failure: failure ?? this.failure,
      saveFailure: saveFailure ?? this.saveFailure,
    );
  }

  @override
  List<Object?> get props => [status, kinds, failure, saveFailure];
}
