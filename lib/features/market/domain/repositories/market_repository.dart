import '../../../../core/result/result.dart';
import '../entities/contract.dart';
import '../entities/purchase_plan.dart';

/// Satınalma planları və müqavilələr.
abstract interface class MarketRepository {
  Future<Result<PlanPage>> getPlans(PlanFilter filter, int page);

  /// Planın bir sətri üçün: "Əvvəl necə alınıb".
  Future<Result<PurchaseHistory>> getPurchaseHistory(int planId);

  Future<Result<void>> setPlanFollowed(int planId, {required bool followed});

  Future<Result<ContractPage>> getContracts(ContractFilter filter, int page);

  /// "Tezliklə bitənlər" hansı məbləğdən göstərilsin (hesabda saxlanır).
  Future<Result<void>> saveMinAmount(int amount);

  /// Bitən müqavilələr haqqında həftəlik məktub.
  Future<Result<void>> setLetter({required bool enabled});
}
