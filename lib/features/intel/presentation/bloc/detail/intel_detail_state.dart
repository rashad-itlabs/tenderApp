part of 'intel_detail_bloc.dart';

final class IntelDetailState<T, Q> extends Equatable {
  const IntelDetailState({required this.query, this.status = LoadStatus.initial, this.data, this.failure});

  final Q query;
  final LoadStatus status;
  final T? data;
  final Failure? failure;

  IntelDetailState<T, Q> copyWith({Q? query, LoadStatus? status, T? data, Failure? failure}) => IntelDetailState(
        query: query ?? this.query,
        status: status ?? this.status,
        data: data ?? this.data,
        failure: failure ?? this.failure,
      );

  @override
  List<Object?> get props => [query, status, data, failure];
}
