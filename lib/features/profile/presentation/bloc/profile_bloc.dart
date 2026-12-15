import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure.dart';
import '../../../categories/domain/repositories/category_repository.dart';
import '../../../subscription/domain/entities/subscription.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// Şəxsi kabinet: cari paket və izlənən kateqoriyalar.
/// İstifadəçi məlumatı [AuthBloc]-dan, sayğaclar isə tətbiq səviyyəli bloc-lardan gəlir.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._subscriptions, this._categories) : super(const ProfileState()) {
    on<ProfileStarted>(_onLoad, transformer: restartable());
    _changes = [
      _subscriptions.changes.listen((_) => add(const ProfileStarted())),
      _categories.changes.listen((_) => add(const ProfileStarted())),
    ];
  }

  final SubscriptionRepository _subscriptions;
  final CategoryRepository _categories;
  late final List<StreamSubscription<void>> _changes;

  Future<void> _onLoad(ProfileStarted event, Emitter<ProfileState> emit) async {
    if (state.status != LoadStatus.success) emit(state.copyWith(status: LoadStatus.loading));
    final (subscription, watched) = await (_subscriptions.getCurrent(), _categories.getWatched()).wait;
    final failure = subscription.failureOrNull ?? watched.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      event.completer?.complete();
      return;
    }
    emit(ProfileState(
      status: LoadStatus.success,
      subscription: subscription.valueOrNull,
      watchedCount: watched.valueOrNull!.length,
    ));
    event.completer?.complete();
  }

  @override
  Future<void> close() async {
    for (final s in _changes) {
      await s.cancel();
    }
    return super.close();
  }
}
