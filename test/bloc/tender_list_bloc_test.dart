import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/constants/app_constants.dart';
import 'package:tender/core/models/paged_result.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/tenders/data/services/mock/tender_mock_data.dart';
import 'package:tender/features/tenders/domain/entities/tender.dart';
import 'package:tender/features/tenders/domain/entities/tender_filter.dart';
import 'package:tender/features/tenders/domain/entities/tender_stats.dart';
import 'package:tender/features/tenders/domain/repositories/tender_repository.dart';
import 'package:tender/features/tenders/presentation/bloc/tender_list/tender_list_bloc.dart';

/// 30 tender, 10-luq səhifələr. [gate] verilibsə, 2-ci və sonrakı səhifələr onu gözləyir.
class _PagedRepository implements TenderRepository {
  static final _all = TenderMockData.all.take(30).map((t) => t.toEntity()).toList();

  Completer<void>? gate;
  Completer<void>? firstPageGate;

  @override
  Future<Result<PagedResult<Tender>>> getTenders(TenderFilter filter, {int page = 1, int? pageSize}) async {
    await (page > 1 ? gate : firstPageGate)?.future;
    return Ok(PagedResult(
      items: _all.skip((page - 1) * 10).take(10).toList(),
      total: _all.length,
      page: page,
      pageSize: 10,
    ));
  }

  @override
  Future<Result<TenderStats>> getStats() async => const Ok(TenderStats(active: 30, newToday: 0, urgent: 0));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 10));

void main() {
  late _PagedRepository repository;
  late TenderListBloc bloc;

  setUp(() async {
    repository = _PagedRepository();
    bloc = TenderListBloc(repository)..add(const TenderListStarted());
    await _settle();
  });

  tearDown(() => bloc.close());

  test('siyahı sona qədər səhifə-səhifə yüklənir', () async {
    expect(bloc.state.tenders, hasLength(10));
    for (var i = 0; i < 5; i++) {
      bloc.add(const TenderListNextPageRequested());
      await _settle();
    }
    expect(bloc.state.tenders, hasLength(30));
    expect(bloc.state.hasMore, isFalse);
  });

  test('növbəti səhifə gələrkən filtr dəyişsə, səhifələmə ilişmir', () async {
    final gate = repository.gate = Completer<void>();
    bloc.add(const TenderListNextPageRequested());
    await _settle();
    expect(bloc.state.loadingMore, isTrue);

    bloc.add(const TenderListQuickFilterChanged(QuickFilter.active));
    await _settle();
    gate.complete();
    await _settle();
    expect(bloc.state.status, LoadStatus.success);
    expect(bloc.state.tenders, hasLength(10));
    expect(bloc.state.loadingMore, isFalse);

    bloc.add(const TenderListNextPageRequested());
    await _settle();
    expect(bloc.state.tenders, hasLength(20));
  });

  test('cavab gələnə qədər mətn dəyişib geri qayıdanda yüklənmə ilişmir', () async {
    final gate = repository.firstPageGate = Completer<void>();
    bloc.add(const TenderListQueryChanged('nasos'));
    await Future<void>.delayed(AppConstants.searchDebounce * 1.5);
    expect(bloc.state.status, LoadStatus.loading);
    bloc
      ..add(const TenderListQueryChanged('nasosl'))
      ..add(const TenderListQueryChanged('nasos'));
    await _settle();
    gate.complete();
    await Future<void>.delayed(AppConstants.searchDebounce * 1.5);
    expect((bloc.state.status, bloc.state.filter.query), (LoadStatus.success, 'nasos'));
  });
}
