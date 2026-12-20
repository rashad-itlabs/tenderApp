import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/models/paged_result.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../categories/data/services/mock_category_service.dart';
import '../../domain/entities/help_request.dart';
import '../../domain/entities/tender_category.dart';
import '../../domain/entities/tender_contacts.dart';
import '../../domain/entities/tender_filter.dart';
import '../models/tender_model.dart';
import 'mock/tender_mock_data.dart';
import 'tender_service.dart';

/// Serverin davranışını təqlid edir (USE_MOCKS və testlər).
class MockTenderService implements TenderService {
  MockTenderService(this._storage);

  final LocalStorage _storage;

  /// Seçilmiş, amma xatırlatması söndürülmüş tenderlər.
  final Set<String> _muted = {};

  Future<void> _latency([double factor = 1]) =>
      Future<void>.delayed(AppConstants.mockLatency * factor);

  @override
  Future<PagedResult<TenderModel>> fetchTenders(TenderFilter filter, {required int page, required int pageSize}) async {
    await _latency();
    final list = _query(filter);
    final start = ((page - 1) * pageSize).clamp(0, list.length);
    final end = (start + pageSize).clamp(0, list.length);
    return PagedResult(items: list.sublist(start, end), total: list.length, page: page, pageSize: pageSize);
  }

  @override
  Future<int> countTenders(TenderFilter filter) async {
    await _latency(.3);
    return _query(filter).length;
  }

  @override
  Future<List<TenderModel>> fetchMatching({required int limit}) async {
    await _latency();
    final watched = _storage.getStringList(StorageKeys.mockWatchedCategories) ?? MockCategoryService.defaultWatched;
    return _query(TenderFilter(categories: watched.map(CategoryCode.fromKey).toSet())).take(limit).toList();
  }

  @override
  Future<TenderModel> fetchTender(String id) async {
    await _latency(.6);
    final t = TenderMockData.byId(id);
    if (t == null) throw const AppException(FailureCode.notFound);
    return t.copyWith(reminderOn: _savedIds.contains(id) && !_muted.contains(id));
  }

  @override
  Future<ContactsAnswer> openContacts(String id) async {
    await _latency(.5);
    return const ContactsOpened(TenderMockData.contacts);
  }

  @override
  Future<TenderStatsModel> fetchStats() async {
    await _latency(.5);
    final now = DateTime.now();
    final active = TenderMockData.all.where((t) => t.deadline!.isAfter(now));
    return TenderStatsModel(
      active: active.length,
      newToday: TenderMockData.all.where((t) => _sameDay(t.publishedAt!, now)).length,
      urgent: active.where((t) => t.deadline!.difference(now) <= const Duration(days: 3)).length,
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
    _muted.remove(id);
    await _storage.setStringList(StorageKeys.mockSavedTenders, ids.toList());
  }

  @override
  Future<void> setReminder(String id, {required bool on}) async {
    if (on) await setSaved(id, saved: true);
    on ? _muted.remove(id) : _muted.add(id);
  }

  @override
  Future<void> requestHelp(HelpRequest request) => _latency();

  // ---------------------------------------------------------------- query

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  List<TenderModel> _query(TenderFilter f) {
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);

    bool publishedWithin(TenderModel t, PublishedPeriod period) {
      final published = t.publishedAt!;
      return switch (period) {
        PublishedPeriod.all => true,
        PublishedPeriod.today => !published.isBefore(startOfToday),
        PublishedPeriod.last3 => published.isAfter(now.subtract(const Duration(days: 3))),
        PublishedPeriod.last7 => published.isAfter(now.subtract(const Duration(days: 7))),
        PublishedPeriod.last30 => published.isAfter(now.subtract(const Duration(days: 30))),
      };
    }

    bool matchesStatus(TenderModel t) {
      final left = t.deadline!.difference(now);
      final open = left > Duration.zero;
      return switch (f.status) {
        DeadlineStatus.all => true,
        DeadlineStatus.activeOnly => open,
        DeadlineStatus.urgent => open && left <= const Duration(days: 3),
        DeadlineStatus.endingIn7 => open && left <= const Duration(days: 7),
        DeadlineStatus.expired => !open,
      };
    }

    bool matchesBudget(TenderModel t) {
      if (!f.hasBudgetRange) return true;
      final budget = t.budget;
      if (budget == null || budget < f.budgetMin) return false;
      return f.budgetMax >= AppConstants.budgetFilterMax || budget <= f.budgetMax;
    }

    bool matchesQuick(TenderModel t) => switch (f.quick) {
          QuickFilter.all => true,
          QuickFilter.active => t.deadline!.isAfter(now),
          QuickFilter.last3 => publishedWithin(t, PublishedPeriod.last3),
          QuickFilter.today => publishedWithin(t, PublishedPeriod.today),
          QuickFilter.last7 => publishedWithin(t, PublishedPeriod.last7),
          QuickFilter.withBudget => t.budget != null,
        };

    final text = f.query.trim().toLowerCase();
    final list = TenderMockData.all
        .where((t) =>
            text.isEmpty ||
            t.title.toLowerCase().contains(text) ||
            t.organization.toLowerCase().contains(text) ||
            t.id.contains(text))
        .where((t) => f.categories.isEmpty || f.categories.contains(t.category))
        .where((t) => f.types.isEmpty || f.types.contains(t.type))
        .where((t) => publishedWithin(t, f.period))
        .where(matchesStatus)
        .where(matchesBudget)
        .where(matchesQuick)
        .toList();

    switch (f.sort) {
      case TenderSort.endingSoon:
        // Bitməmişlər əvvəl, ən yaxın son tarix birinci.
        list.sort((a, b) {
          final ea = a.deadline!.isAfter(now), eb = b.deadline!.isAfter(now);
          if (ea != eb) return ea ? -1 : 1;
          return a.deadline!.compareTo(b.deadline!);
        });
      case TenderSort.budgetDesc:
        list.sort((a, b) => (b.budget ?? -1).compareTo(a.budget ?? -1));
      case TenderSort.budgetAsc:
        list.sort((a, b) => (a.budget ?? double.infinity).compareTo(b.budget ?? double.infinity));
      case TenderSort.oldest:
        list.sort((a, b) => a.publishedAt!.compareTo(b.publishedAt!));
      case TenderSort.newest:
        list.sort((a, b) => b.publishedAt!.compareTo(a.publishedAt!));
    }
    return list;
  }
}
