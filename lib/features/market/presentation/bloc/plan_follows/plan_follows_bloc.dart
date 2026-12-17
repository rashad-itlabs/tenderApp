import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/purchase_plan.dart';
import '../../../domain/repositories/market_repository.dart';

part 'plan_follows_event.dart';
part 'plan_follows_state.dart';

/// Planlaşdırılan satınalmaların izlənməsi. Siyahının öz cavabının üstündə yalnız dəyişiklikləri saxlayır.
class PlanFollowsBloc extends Bloc<PlanFollowsEvent, PlanFollowsState> {
  PlanFollowsBloc(this._repository) : super(const PlanFollowsState()) {
    on<PlanFollowsCounted>((e, emit) => emit(state.copyWith(count: e.count)));
    on<PlanFollowToggled>(_onToggled, transformer: sequential());
  }

  final MarketRepository _repository;

  Future<void> _onToggled(PlanFollowToggled event, Emitter<PlanFollowsState> emit) async {
    final follow = !state.isFollowed(event.line);

    // Optimistik yeniləmə.
    emit(state.withFollowed(event.line.id, followed: follow));
    final result = await _repository.setPlanFollowed(event.line.id, followed: follow);
    emit(switch (result) {
      Ok() => state.copyWith(change: Notice((followed: follow, failure: null))),
      Err(:final failure) => state
          .withFollowed(event.line.id, followed: !follow)
          .copyWith(change: Notice((followed: !follow, failure: failure))),
    });
  }
}
