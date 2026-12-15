part of 'profile_bloc.dart';

final class ProfileState extends Equatable {
  const ProfileState({
    this.status = LoadStatus.initial,
    this.subscription,
    this.watchedCount = 0,
    this.failure,
  });

  final LoadStatus status;
  final Subscription? subscription;
  final int watchedCount;
  final Failure? failure;

  /// `null` — limitsiz; paket yoxdursa 1.
  int? get categoryLimit => subscription == null ? 1 : subscription!.plan.categoryLimit;

  ProfileState copyWith({LoadStatus? status, Failure? failure}) => ProfileState(
        status: status ?? this.status,
        subscription: subscription,
        watchedCount: watchedCount,
        failure: failure ?? this.failure,
      );

  @override
  List<Object?> get props => [status, subscription, watchedCount, failure];
}
