part of 'saved_tenders_bloc.dart';

final class SavedTendersState extends Equatable {
  const SavedTendersState({
    this.status = LoadStatus.initial,
    this.ids = const {},
    this.tenders = const [],
    this.failure,
    this.actionFailure,
  });

  final LoadStatus status;
  final Set<String> ids;
  final List<Tender> tenders;
  final Failure? failure;
  final Notice<Failure>? actionFailure;

  bool isSaved(String id) => ids.contains(id);

  SavedTendersState copyWith({
    LoadStatus? status,
    Set<String>? ids,
    List<Tender>? tenders,
    Failure? failure,
    Notice<Failure>? actionFailure,
  }) {
    return SavedTendersState(
      status: status ?? this.status,
      ids: ids ?? this.ids,
      tenders: tenders ?? this.tenders,
      failure: failure ?? this.failure,
      actionFailure: actionFailure ?? this.actionFailure,
    );
  }

  @override
  List<Object?> get props => [status, ids, tenders, failure, actionFailure];
}
