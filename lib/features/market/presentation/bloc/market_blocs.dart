import '../../../intel/presentation/bloc/detail/intel_detail_bloc.dart';
import '../../../intel/presentation/bloc/list/intel_list_bloc.dart';
import '../../domain/entities/contract.dart';
import '../../domain/entities/purchase_plan.dart';

export '../../../intel/presentation/bloc/detail/intel_detail_bloc.dart';
export '../../../intel/presentation/bloc/list/intel_list_bloc.dart';

// Siyahı və tək cavab üçün "Kəşfiyyat"ın bloc-ları istifadə olunur.
typedef PlansBloc = IntelListBloc<PlanLine, PlanFilter>;
typedef PlansState = IntelListState<PlanLine, PlanFilter>;
typedef PurchaseHistoryBloc = IntelDetailBloc<PurchaseHistory, int>;
typedef PurchaseHistoryState = IntelDetailState<PurchaseHistory, int>;
typedef ContractsBloc = IntelListBloc<Contract, ContractFilter>;
typedef ContractsState = IntelListState<Contract, ContractFilter>;
