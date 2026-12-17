import '../../../../core/result/result.dart';
import '../../domain/entities/contract.dart';
import '../../domain/entities/purchase_plan.dart';
import '../../domain/repositories/market_repository.dart';
import '../services/market_service.dart';

class MarketRepositoryImpl implements MarketRepository {
  const MarketRepositoryImpl(this._service);

  final MarketService _service;

  @override
  Future<Result<PlanPage>> getPlans(PlanFilter filter, int page) => guard(() => _service.fetchPlans(filter, page));

  @override
  Future<Result<PurchaseHistory>> getPurchaseHistory(int planId) => guard(() => _service.fetchPurchaseHistory(planId));

  @override
  Future<Result<void>> setPlanFollowed(int planId, {required bool followed}) =>
      guard(() => _service.setPlanFollowed(planId, followed: followed));

  @override
  Future<Result<ContractPage>> getContracts(ContractFilter filter, int page) =>
      guard(() => _service.fetchContracts(filter, page));

  @override
  Future<Result<void>> saveMinAmount(int amount) => guard(() => _service.saveMinAmount(amount));

  @override
  Future<Result<void>> setLetter({required bool enabled}) => guard(() => _service.setLetter(enabled: enabled));
}
