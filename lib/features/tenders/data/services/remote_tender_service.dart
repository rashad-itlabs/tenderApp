import '../../../../core/config/api_config.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/models/paged_result.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../../../core/utils/server_time.dart';
import '../../domain/entities/help_request.dart';
import '../../domain/entities/tender_contacts.dart';
import '../../domain/entities/tender_filter.dart';
import '../models/tender_model.dart';
import '../models/tender_query.dart';
import 'contacts_opener.dart' as opener;
import 'tender_service.dart';

class RemoteTenderService implements TenderService {
  const RemoteTenderService(this._api);

  final ApiClient _api;

  static const _saved = '/api/user/saved-tenders';

  /// Serverin bir səhifədə verdiyi maksimum.
  static const _maxPageSize = 100;

  static List<TenderModel> _items(Json json) {
    if (json.flag('locked')) throw const AppException(FailureCode.subscriptionRequired);
    return json.objects('items').map(TenderModel.fromListJson).toList();
  }

  @override
  Future<PagedResult<TenderModel>> fetchTenders(TenderFilter filter, {required int page, required int pageSize}) async {
    final json = await _api.get('/api/tenders', query: TenderQuery.fromFilter(filter, page: page, pageSize: pageSize));
    return PagedResult(
      items: _items(json),
      total: json.integer('total_items') ?? 0,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<int> countTenders(TenderFilter filter) async {
    final json = await _api.get('/api/tenders', query: TenderQuery.count(filter));
    return json.integer('total_items') ?? 0;
  }

  @override
  Future<List<TenderModel>> fetchMatching({required int limit}) async =>
      _items(await _api.get('/api/user/matching-tenders', query: {'page_size': '$limit'}));

  @override
  Future<TenderModel> fetchTender(String id) async =>
      TenderModel.fromDetailJson(await _api.get('/api/mobile/tenders/$id', timeout: ApiConfig.tenderTimeout));

  @override
  Future<ContactsAnswer> openContacts(String id) => opener.openContacts(_api, {'tender': int.parse(id)});

  @override
  Future<TenderStatsModel> fetchStats() async {
    final stats = _api.get('/api/stats');
    final active = countTenders(const TenderFilter(status: DeadlineStatus.activeOnly));
    final urgent = countTenders(const TenderFilter(status: DeadlineStatus.urgent));
    // `Future.wait` ilk xətanı olduğu kimi ötürür (record `.wait` onu bükür).
    await Future.wait([stats, active, urgent]);
    final summary = await stats;
    return TenderStatsModel(
      active: await active,
      newToday: summary.integer('today_tenders') ?? 0,
      urgent: await urgent,
      lastSyncedAt: ServerTime.utc(summary['last_check']),
    );
  }

  @override
  Future<List<String>> fetchSavedIds() async {
    final json = await _api.get('$_saved/ids');
    return [for (final id in json['ids'] as List<dynamic>? ?? const []) id.toString()];
  }

  @override
  Future<List<TenderModel>> fetchSavedTenders() async {
    final all = <TenderModel>[];
    for (var page = 1, pages = 1; page <= pages; page++) {
      final json = await _api.get(_saved, query: {'page': '$page', 'page_size': '$_maxPageSize'});
      all.addAll(_items(json));
      pages = json.integer('total_pages') ?? 1;
    }
    return all;
  }

  @override
  Future<void> setSaved(String id, {required bool saved}) => saved ? _api.post('$_saved/$id') : _api.delete('$_saved/$id');

  @override
  Future<void> setReminder(String id, {required bool on}) async {
    // Yeni seçilmiş tenderin xatırlatması serverdə özü aktiv olur; əvvəldən
    // seçilmiş tenderə POST təsir etmir, ona görə PATCH hər halda lazımdır.
    if (on) await _api.post('$_saved/$id');
    await _api.patch('$_saved/$id', body: {'remind': on});
  }

  @override
  Future<void> requestHelp(HelpRequest r) => _api.post('/api/tenders/${r.tenderId}/help-request', body: {
        'full_name': r.fullName,
        'company_name': r.companyName,
        'email': r.email,
        'phone': r.phone,
        'note': r.note,
      });
}
