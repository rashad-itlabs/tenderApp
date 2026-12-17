import '../../../../core/network/api_client.dart';
import '../../domain/entities/contract.dart';
import '../../domain/entities/purchase_plan.dart';
import '../models/market_json.dart';
import '../models/market_query.dart';
import 'market_service.dart';

class RemoteMarketService implements MarketService {
  const RemoteMarketService(this._api);

  final ApiClient _api;

  static const _plans = '/api/mobile/purchase-plans';
  static const _follows = '/api/purchase-plans/follows';

  @override
  Future<PlanPage> fetchPlans(PlanFilter filter, int page) async =>
      MarketJson.plans(await _api.get(_plans, query: MarketQuery.plans(filter, page)));

  @override
  Future<PurchaseHistory> fetchPurchaseHistory(int planId) async =>
      MarketJson.history(await _api.get('$_plans/$planId/history'));

  @override
  Future<void> setPlanFollowed(int planId, {required bool followed}) => followed
      ? _api.post(_follows, body: {'line_id': planId})
      : _api.delete(_follows, query: {'line_id': '$planId'});

  @override
  Future<ContractPage> fetchContracts(ContractFilter filter, int page) async =>
      MarketJson.contracts(await _api.get('/api/mobile/contracts', query: MarketQuery.contracts(filter, page)));

  @override
  Future<void> saveMinAmount(int amount) => _api.post('/api/contracts/min-amount', body: {'amount': amount});

  @override
  Future<void> setLetter({required bool enabled}) => _api.post('/api/contracts/letter', body: {'on': enabled});
}
