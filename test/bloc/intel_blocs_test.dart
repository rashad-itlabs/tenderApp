import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/constants/app_constants.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/intel/domain/entities/company.dart';
import 'package:tender/features/intel/domain/entities/intel.dart';
import 'package:tender/features/intel/domain/entities/past_tender.dart';
import 'package:tender/features/intel/domain/repositories/intel_repository.dart';
import 'package:tender/features/intel/presentation/bloc/availability/intel_availability_bloc.dart';
import 'package:tender/features/intel/presentation/bloc/detail/intel_detail_bloc.dart';
import 'package:tender/features/intel/presentation/bloc/follows/follows_bloc.dart';
import 'package:tender/features/intel/presentation/bloc/list/intel_list_bloc.dart';

const _access = IntelAccess(paid: true, freeDays: 30);
const _offline = Failure(FailureCode.network);
const _allSections = MarketSections(intel: true, plans: true, contracts: true);

Future<void> _settle([Duration time = const Duration(milliseconds: 10)]) => Future<void>.delayed(time);

/// 60 sətir, 25-lik səhifələr. [gate] verilibsə, cavab onu gözləyir.
class _Pages {
  Completer<void>? gate;
  bool fail = false;
  final requests = <(String, int)>[];

  Future<Result<IntelPage<PastTender>>> load(PastTenderFilter filter, int page) async {
    requests.add((filter.query, page));
    final fail = this.fail;
    await gate?.future;
    if (fail) return const Err(_offline);
    return Ok(IntelPage(
      items: [
        for (var i = (page - 1) * 25; i < page * 25 && i < 60; i++)
          PastTender(id: '${filter.query}$i', title: 'Tender $i', sourceUrl: ''),
      ],
      total: 60,
      page: page,
      pages: 3,
      access: _access,
    ));
  }
}

class _FollowsRepository implements IntelRepository {
  Result<void> answer = const Ok(null);
  int? limit = 10;

  @override
  Future<Result<CompanyFollows>> getFollows() async => Ok(CompanyFollows(names: const {'A': 'A MMC'}, limit: limit));

  @override
  Future<Result<void>> setFollowed(String key, {required bool followed}) async {
    await _settle(const Duration(milliseconds: 5));
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _AvailabilityRepository implements IntelRepository {
  @override
  MarketSections lastKnownSections = _allSections;
  Result<MarketSections> answer = const Ok(_allSections);

  @override
  Future<Result<MarketSections>> getSections() async {
    await _settle(const Duration(milliseconds: 5));
    return answer;
  }

  @override
  Future<void> forgetSections() async => lastKnownSections = const MarketSections();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('IntelListBloc', () {
    late _Pages pages;
    late PastTendersBloc bloc;

    setUp(() async {
      pages = _Pages();
      bloc = IntelListBloc(pages.load, const PastTenderFilter())..add(const IntelListRefreshed());
      await _settle();
    });

    tearDown(() => bloc.close());

    test('sona qədər səhifə-səhifə yüklənir', () async {
      expect(bloc.state.items, hasLength(25));
      for (var i = 0; i < 4; i++) {
        bloc.add(const IntelListNextPageRequested());
        await _settle();
      }
      expect(bloc.state.items.map((t) => t.id).toSet(), hasLength(60));
      expect((bloc.state.hasMore, bloc.state.loadingMore), (false, false));
      expect(pages.requests, hasLength(3));
    });

    test('filtr dəyişəndə köhnə səhifənin cavabı atılır', () async {
      final gate = pages.gate = Completer<void>();
      bloc.add(const IntelListNextPageRequested());
      await _settle();
      expect(bloc.state.loadingMore, isTrue);
      pages.gate = null;
      bloc.add(const IntelListFilterChanged(PastTenderFilter(cancelled: true)));
      await _settle();
      gate.complete();
      await _settle();
      expect((bloc.state.items.length, bloc.state.loadingMore, bloc.state.filter.cancelled), (25, false, true));
    });

    test('axtarış: yalnız son mətn göndərilir', () async {
      bloc
        ..add(const IntelListQueryChanged('na'))
        ..add(const IntelListQueryChanged('nasos '));
      await _settle(AppConstants.searchDebounce * 1.5);
      expect(pages.requests, [('', 1), ('nasos', 1)]);
      expect(bloc.state.items.first.id, 'nasos0');
    });

    test('cavab gələnə qədər mətn dəyişib geri qayıdanda yüklənmə ilişmir', () async {
      pages.gate = Completer<void>();
      bloc.add(const IntelListQueryChanged('nasos'));
      await _settle(AppConstants.searchDebounce * 1.5);
      expect(bloc.state.status, LoadStatus.loading);
      bloc
        ..add(const IntelListQueryChanged('nasosl'))
        ..add(const IntelListQueryChanged('nasos'));
      await _settle();
      pages.gate!.complete();
      await _settle(AppConstants.searchDebounce * 1.5);
      expect((bloc.state.status, bloc.state.items.first.id), (LoadStatus.success, 'nasos0'));
    });

    test('yeniləmə alınmasa, siyahı qalır', () async {
      pages.fail = true;
      final done = Completer<void>();
      bloc.add(IntelListRefreshed(completer: done));
      await done.future;
      expect((bloc.state.status, bloc.state.failure, bloc.state.items.length), (LoadStatus.failure, _offline, 25));
    });
  });

  group('IntelDetailBloc', () {
    test('yeni dövr alınmasa, seçim ekrandakı nəticəyə qayıdır', () async {
      const all = (key: 'A', period: IntelPeriod.all);
      const year = (key: 'A', period: IntelPeriod.year);
      var fail = false;
      final bloc = IntelDetailBloc<String, CompanyQuery>((q) async => fail ? const Err(_offline) : Ok(q.period.name), all);
      addTearDown(bloc.close);

      bloc.add(const IntelDetailRefreshed());
      await _settle();
      expect((bloc.state.status, bloc.state.data), (LoadStatus.success, 'all'));

      fail = true;
      bloc.add(const IntelDetailQueryChanged(year));
      await _settle();
      expect((bloc.state.status, bloc.state.data, bloc.state.query), (LoadStatus.failure, 'all', all));

      fail = false;
      bloc.add(const IntelDetailQueryChanged(year));
      await _settle();
      expect((bloc.state.status, bloc.state.data, bloc.state.query), (LoadStatus.success, 'year', year));
    });
  });

  group('IntelAvailabilityBloc', () {
    test('son məlum cavabla başlayır, server cavabı onu əvəz edir', () async {
      final repository = _AvailabilityRepository()..answer = const Ok(MarketSections(contracts: true));
      final bloc = IntelAvailabilityBloc(repository);
      addTearDown(bloc.close);
      expect(bloc.state.enabled, isTrue);
      bloc.add(const IntelAvailabilityRequested());
      await _settle();
      // Hər bölmənin öz açarı var.
      expect((bloc.state.enabled, bloc.state.sections.plans, bloc.state.sections.contracts), (false, false, true));
    });

    test('cavab alınmasa, vəziyyət dəyişmir', () async {
      final repository = _AvailabilityRepository()..answer = const Err(_offline);
      final bloc = IntelAvailabilityBloc(repository)..add(const IntelAvailabilityRequested());
      addTearDown(bloc.close);
      await _settle();
      expect(bloc.state.enabled, isTrue);
    });

    test('hesabdan çıxanda təmizlənir, gecikmiş cavab yazılmır', () async {
      final repository = _AvailabilityRepository();
      final bloc = IntelAvailabilityBloc(repository)..add(const IntelAvailabilityRequested());
      addTearDown(bloc.close);
      await _settle(const Duration(milliseconds: 1));
      bloc.add(const IntelAvailabilityCleared());
      await _settle(const Duration(milliseconds: 20));
      expect((bloc.state.sections.any, repository.lastKnownSections.any), (false, false));
    });
  });

  group('FollowsBloc', () {
    late _FollowsRepository repository;
    late FollowsBloc bloc;

    setUp(() async {
      repository = _FollowsRepository();
      bloc = FollowsBloc(repository)..add(const FollowsStarted());
      await _settle();
    });

    tearDown(() => bloc.close());

    test('izləmə dərhal görünür', () async {
      expect((bloc.state.isFollowed('A'), bloc.state.isFollowed('B'), bloc.state.locked), (true, false, false));
      bloc.add(const FollowToggled(key: 'B', name: 'B MMC'));
      await _settle(Duration.zero);
      expect(bloc.state.isFollowed('B'), isTrue);
      await _settle();
      expect(bloc.state.names, {'A': 'A MMC', 'B': 'B MMC'});
      expect(bloc.state.change?.value, (followed: true, failure: null));
    });

    test('server qəbul etməsə, geri qaytarılır', () async {
      const failure = Failure(FailureCode.rejected, 'Limitə çatdınız');
      repository.answer = const Err(failure);
      bloc.add(const FollowToggled(key: 'A', name: 'A MMC'));
      await _settle(Duration.zero);
      expect(bloc.state.isFollowed('A'), isFalse);
      await _settle();
      expect(bloc.state.isFollowed('A'), isTrue);
      expect(bloc.state.change?.value, (followed: true, failure: failure));
    });

    test('hesabdan çıxanda təmizlənir, gecikmiş cavab yazılmır', () async {
      bloc
        ..add(const FollowToggled(key: 'B', name: 'B MMC'))
        ..add(const FollowsCleared());
      await _settle(const Duration(milliseconds: 20));
      expect(bloc.state, const FollowsState());
    });
  });
}
