import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/notice.dart';
import '../../../../core/bloc/status.dart';
import '../../../../core/errors/failure.dart';
import '../../../categories/domain/repositories/category_repository.dart';
import '../../../subscription/domain/entities/plan_terms.dart';
import '../../../subscription/domain/entities/subscription.dart';
import '../../../subscription/domain/repositories/subscription_repository.dart';
import '../../domain/repositories/profile_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// Şəxsi kabinet: cari paket və izlənən kateqoriyalar.
/// İstifadəçi məlumatı [AuthBloc]-dan, sayğaclar isə tətbiq səviyyəli bloc-lardan gəlir.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._subscriptions, this._categories, this._profile) : super(const ProfileState()) {
    on<ProfileStarted>(_onLoad, transformer: restartable());
    on<ProfileTestEmailRequested>(_onTestEmail, transformer: droppable());
    _changes = [
      _subscriptions.changes.listen((_) => add(const ProfileStarted())),
      _categories.changes.listen((_) => add(const ProfileStarted())),
    ];
  }

  final SubscriptionRepository _subscriptions;
  final CategoryRepository _categories;
  final ProfileRepository _profile;
  late final List<StreamSubscription<void>> _changes;

  Future<void> _onLoad(ProfileStarted event, Emitter<ProfileState> emit) async {
    if (state.status != LoadStatus.success) emit(state.copyWith(status: LoadStatus.loading));
    final (subscription, watched, terms, canDelete) = await (
      _subscriptions.getCurrent(),
      _categories.getWatched(),
      _subscriptions.getTerms(),
      _profile.canDeleteAccount(),
    ).wait;
    final failure = subscription.failureOrNull ?? watched.failureOrNull;
    if (failure != null) {
      emit(state.copyWith(status: LoadStatus.failure, failure: failure));
      event.completer?.complete();
      return;
    }
    emit(ProfileState(
      status: LoadStatus.success,
      subscription: subscription.valueOrNull,
      terms: terms.valueOrNull ?? const PlanTerms(),
      watchedCount: watched.valueOrNull!.codes.length,
      categoryLimit: watched.valueOrNull!.limit,
      canDelete: canDelete.valueOrNull ?? false,
    ));
    event.completer?.complete();
  }

  Future<void> _onTestEmail(ProfileTestEmailRequested event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(testEmailStatus: FormStatus.submitting));
    final result = await _profile.sendTestEmail();
    emit(state.copyWith(
      testEmailStatus: result.isOk ? FormStatus.success : FormStatus.failure,
      testEmail: Notice(result.failureOrNull),
    ));
  }

  @override
  Future<void> close() async {
    for (final s in _changes) {
      await s.cancel();
    }
    return super.close();
  }
}
