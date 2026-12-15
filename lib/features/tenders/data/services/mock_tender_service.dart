import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/models/paged_result.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/tender_model.dart';
import 'mock/tender_mock_data.dart';
import 'tender_service.dart';

/// Backend hazır olana qədər serverin davranışını təqlid edir.
class MockTenderService implements TenderService {
  MockTenderService(this._storage);

  final LocalStorage _storage;
  final Set<String> _followed = {};

  Future<void> _latency([double factor = 1]) =>
      Future<void>.delayed(AppConstants.mockLatency * factor);

  @override
  Future<PagedResult<TenderModel>> fetchTenders(Map<String, String> query) async {
    await _latency();
    final page = int.tryParse(query['page'] ?? '') ?? 1;
    final size = int.tryParse(query['page_size'] ?? '') ?? AppConstants.pageSize;
    final list = _query(query);
    final start = ((page - 1) * size).clamp(0, list.length);
    final end = (start + size).clamp(0, list.length);
    return PagedResult(items: list.sublist(start, end), total: list.length, page: page, pageSize: size);
  }

  @override
  Future<int> countTenders(Map<String, String> query) async {
    await _latency(.3);
    return _query(query).length;
  }

  @override
  Future<TenderModel> fetchTender(String id) async {
    await _latency(.6);
    final t = TenderMockData.byId(id);
    if (t == null) throw const AppException(FailureCode.notFound);
    return t;
  }

  @override
  Future<TenderStatsModel> fetchStats() async {
    await _latency(.5);
    final now = DateTime.now();
    final active = TenderMockData.all.where((t) => t.deadline.isAfter(now));
    return TenderStatsModel(
      active: active.length,
      newToday: TenderMockData.all.where((t) => _sameDay(t.publishedAt, now)).length,
      urgent: active.where((t) => t.deadline.difference(now) <= const Duration(days: 3)).length,
      lastSyncedAt: now.subtract(const Duration(minutes: 2)),
    );
  }

  Set<String> get _savedIds {
    final stored = _storage.getStringList(StorageKeys.mockSavedTenders);
    if (stored != null) return stored.toSet();
    // İlk açılışda bir nümunə seçilmiş olsun.
    final seed = TenderMockData.all.where((t) => t.title.startsWith('Müəssisənin inzibati')).map((t) => t.id).toSet();
    _storage.setStringList(StorageKeys.mockSavedTenders, seed.toList());
    return seed;
  }

  @override
  Future<List<String>> fetchSavedIds() async {
    await _latency(.3);
    return _savedIds.toList();
  }

  @override
  Future<List<TenderModel>> fetchSavedTenders() async {
    await _latency();
    final ids = _savedIds;
    return TenderMockData.all.where((t) => ids.contains(t.id)).toList().reversed.toList();
  }

  @override
  Future<void> setSaved(String id, {required bool saved}) async {
    await _latency(.3);
    final ids = _savedIds;
    saved ? ids.add(id) : ids.remove(id);
    await _storage.setStringList(StorageKeys.mockSavedTenders, ids.toList());
  }

  @override
  Future<bool> fetchFollowed(String id) async {
    await _latency(.2);
    return _followed.contains(id);
  }

  @override
  Future<void> setFollowed(String id, {required bool followed}) async {
    await _latency(.3);
    followed ? _followed.add(id) : _followed.remove(id);
  }

  // ---------------------------------------------------------------- query

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  List<TenderModel> _query(Map<String, String> q) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    Iterable<TenderModel> it = TenderMockData.all;

    final text = q['q']?.toLowerCase();
    if (text != null && text.isNotEmpty) {
      it = it.where((t) =>
          t.title.toLowerCase().contains(text) || t.organization.toLowerCase().contains(text) || t.id.contains(text));
    }

    final cats = q['categories']?.split(',').toSet();
    if (cats != null) it = it.where((t) => cats.contains(t.category));

    final types = q['types']?.split(',').toSet();
    if (types != null) it = it.where((t) => types.contains(t.procurementType));

    bool publishedWithin(TenderModel t, String period) => switch (period) {
          'today' => !t.publishedAt.isBefore(startOfToday),
          'last3' => t.publishedAt.isAfter(now.subtract(const Duration(days: 3))),
          'last7' => t.publishedAt.isAfter(now.subtract(const Duration(days: 7))),
          'last30' => t.publishedAt.isAfter(now.subtract(const Duration(days: 30))),
          _ => true,
        };

    final period = q['period'];
    if (period != null) it = it.where((t) => publishedWithin(t, period));

    final status = q['status'];
    if (status != null) {
      it = it.where((t) {
        final left = t.deadline.difference(now);
        return switch (status) {
          'activeOnly' => left > Duration.zero,
          'urgent' => left > Duration.zero && left <= const Duration(days: 3),
          'endingIn7' => left > Duration.zero && left <= const Duration(days: 7),
          'expired' => left <= Duration.zero,
          _ => true,
        };
      });
    }

    final min = double.tryParse(q['budget_min'] ?? '');
    final max = double.tryParse(q['budget_max'] ?? '');
    if (min != null || max != null) {
      it = it.where((t) {
        final b = t.budget;
        if (b == null) return false;
        if (min != null && b < min) return false;
        if (max != null && max < AppConstants.budgetFilterMax && b > max) return false;
        return true;
      });
    }

    it = switch (q['quick']) {
      'active' => it.where((t) => t.deadline.isAfter(now)),
      'last3' => it.where((t) => publishedWithin(t, 'last3')),
      'today' => it.where((t) => publishedWithin(t, 'today')),
      'last7' => it.where((t) => publishedWithin(t, 'last7')),
      'withBudget' => it.where((t) => t.budget != null),
      _ => it,
    };

    final list = it.toList();
    switch (q['sort']) {
      case 'endingSoon':
        // Bitməmişlər əvvəl, ən yaxın son tarix birinci.
        list.sort((a, b) {
          final ea = a.deadline.isAfter(now), eb = b.deadline.isAfter(now);
          if (ea != eb) return ea ? -1 : 1;
          return a.deadline.compareTo(b.deadline);
        });
      case 'budgetDesc':
        list.sort((a, b) => (b.budget ?? -1).compareTo(a.budget ?? -1));
      case 'budgetAsc':
        list.sort((a, b) => (a.budget ?? double.infinity).compareTo(b.budget ?? double.infinity));
      case 'oldest':
        list.sort((a, b) => a.publishedAt.compareTo(b.publishedAt));
      default:
        list.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    }
    return list;
  }
}
