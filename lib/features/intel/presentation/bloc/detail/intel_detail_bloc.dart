import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../domain/entities/company.dart';
import '../../../domain/entities/market_analytics.dart';
import '../../../domain/repositories/intel_repository.dart';

part 'intel_detail_event.dart';
part 'intel_detail_state.dart';

typedef CompetitorBloc = IntelDetailBloc<CompetitorProfile, CompanyQuery>;
typedef BuyerBloc = IntelDetailBloc<BuyerProfile, CompanyQuery>;
typedef AnalyticsBloc = IntelDetailBloc<MarketAnalytics, AnalyticsQuery>;

/// Bir cavabdan ibarət ekranlar: şirkət və təşkilat profili, bazar analitikası.
/// [Q] dəyişəndə (dövr, kateqoriya) yenidən yüklənir, əvvəlki nəticə o vaxta qədər qalır.
class IntelDetailBloc<T, Q> extends Bloc<IntelDetailEvent<Q>, IntelDetailState<T, Q>> {
  IntelDetailBloc(this._load, Q query, {Stream<void>? accessChanges}) : super(IntelDetailState(query: query)) {
    on<IntelDetailEvent<Q>>(_onRequested, transformer: restartable());
    _accessChanges = accessChanges?.listen((_) => add(IntelDetailRefreshed<Q>()));
  }

  final Future<Result<T>> Function(Q query) _load;
  late final StreamSubscription<void>? _accessChanges;

  /// Ekrandakı nəticənin sorğusu: yenisi alınmasa, seçim ona qayıdır.
  Q? _loaded;

  Future<void> _onRequested(IntelDetailEvent<Q> event, Emitter<IntelDetailState<T, Q>> emit) async {
    final query = switch (event) {
      IntelDetailRefreshed() => state.query,
      IntelDetailQueryChanged(:final query) => query,
    };
    emit(state.copyWith(query: query, status: LoadStatus.loading));
    final result = await _load(query);
    if (!emit.isDone) {
      switch (result) {
        case Ok(:final value):
          _loaded = query;
          emit(state.copyWith(status: LoadStatus.success, data: value));
        case Err(:final failure):
          emit(state.copyWith(status: LoadStatus.failure, failure: failure, query: _loaded));
      }
    }
    if (event case IntelDetailRefreshed(:final completer)) completer?.complete();
  }

  @override
  Future<void> close() async {
    await _accessChanges?.cancel();
    return super.close();
  }
}
