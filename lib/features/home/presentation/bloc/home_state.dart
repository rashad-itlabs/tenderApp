part of 'home_bloc.dart';

final class HomeState extends Equatable {
  const HomeState({
    this.status = LoadStatus.initial,
    this.stats,
    this.subscription,
    this.watched = const [],
    this.tenders = const [],
    this.tendersLocked = false,
    this.failure,
  });

  final LoadStatus status;
  final TenderStats? stats;

  /// `null` — aktiv paket yoxdur.
  final Subscription? subscription;
  final List<TenderCategory> watched;
  final List<Tender> tenders;

  /// Tenderləri görmək üçün aktiv paket lazımdır.
  final bool tendersLocked;
  final Failure? failure;

  bool get hasData => stats != null;

  HomeState copyWith({LoadStatus? status, Failure? failure}) => HomeState(
        status: status ?? this.status,
        stats: stats,
        subscription: subscription,
        watched: watched,
        tenders: tenders,
        tendersLocked: tendersLocked,
        failure: failure ?? this.failure,
      );

  @override
  List<Object?> get props => [status, stats, subscription, watched, tenders, tendersLocked, failure];
}
