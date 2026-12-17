import '../../domain/entities/contract.dart';
import '../../domain/entities/purchase_plan.dart';

/// Satınalma planları və müqavilələrin API-si (docs/MOBILE-API.md, §6).
abstract interface class MarketService {
  /// `GET /api/mobile/purchase-plans`
  Future<PlanPage> fetchPlans(PlanFilter filter, int page);

  /// `GET /api/mobile/purchase-plans/{id}/history`
  Future<PurchaseHistory> fetchPurchaseHistory(int planId);

  /// `POST /api/purchase-plans/follows` və `DELETE /api/purchase-plans/follows?line_id=`
  Future<void> setPlanFollowed(int planId, {required bool followed});

  /// `GET /api/mobile/contracts`
  Future<ContractPage> fetchContracts(ContractFilter filter, int page);

  /// `POST /api/contracts/min-amount`
  Future<void> saveMinAmount(int amount);

  /// `POST /api/contracts/letter`
  Future<void> setLetter({required bool enabled});
}
