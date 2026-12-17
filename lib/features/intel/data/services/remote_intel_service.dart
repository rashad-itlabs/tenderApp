import '../../../../core/network/api_client.dart';
import '../../../../core/utils/json_x.dart';
import '../../../account/data/account_api.dart';
import '../../../tenders/data/models/category_names.dart';
import '../../domain/entities/company.dart';
import '../../domain/entities/intel.dart';
import '../../domain/entities/market_analytics.dart';
import '../../domain/entities/past_tender.dart';
import '../../domain/repositories/intel_repository.dart';
import '../models/intel_json.dart';
import '../models/intel_query.dart';
import 'intel_service.dart';

class RemoteIntelService implements IntelService {
  const RemoteIntelService(this._api, this._account);

  final ApiClient _api;
  final AccountApi _account;

  static const _root = '/api/mobile/intel';
  static const _follows = '/api/intel/follows';

  @override
  Future<MarketSections> fetchSections() async => (await _account.fetch()).sections;

  @override
  Future<IntelPage<PastTender>> fetchPastTenders(PastTenderFilter filter, int page) async =>
      IntelJson.pastTenders(await _api.get('$_root/past-tenders', query: IntelQuery.pastTenders(filter, page)));

  @override
  Future<IntelPage<Competitor>> fetchCompetitors(CompanyFilter<CompetitorSort> filter, int page) async =>
      IntelJson.competitors(await _api.get('$_root/competitors', query: IntelQuery.competitors(filter, page)));

  @override
  Future<CompetitorProfile> fetchCompetitor(CompanyQuery query) async =>
      IntelJson.competitorProfile(await _api.get('$_root/competitors/profile', query: _company(query)));

  @override
  Future<IntelPage<Buyer>> fetchBuyers(CompanyFilter<BuyerSort> filter, int page) async =>
      IntelJson.buyers(await _api.get('$_root/buyers', query: IntelQuery.buyers(filter, page)));

  @override
  Future<BuyerProfile> fetchBuyer(CompanyQuery query) async =>
      IntelJson.buyerProfile(await _api.get('$_root/buyers/profile', query: _company(query)));

  @override
  Future<MarketAnalytics> fetchAnalytics(AnalyticsQuery query) async => IntelJson.analytics(
        await _api.get('$_root/analytics', query: {
          'period': query.period.apiName,
          'category': ?query.category?.apiName,
        }),
      );

  @override
  Future<CompanyFollows> fetchFollows() async {
    final json = await _api.get(_follows);
    return CompanyFollows(
      names: {
        for (final row in json.objects('items'))
          ?row.text('winner_key'): row.text('display_name') ?? row.text('winner_key') ?? '',
      },
      limit: json.integer('limit'),
    );
  }

  @override
  Future<void> setFollowed(String key, {required bool followed}) => followed
      ? _api.post(_follows, body: {'key': key})
      : _api.delete(_follows, query: {'key': key});

  static Map<String, String> _company(CompanyQuery query) => {'key': query.key, 'period': query.period.apiName};
}
