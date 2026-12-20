import '../../../../core/models/paged_result.dart';
import '../../../../core/result/result.dart';
import '../entities/help_request.dart';
import '../entities/tender.dart';
import '../entities/tender_filter.dart';
import '../entities/tender_stats.dart';

abstract interface class TenderRepository {
  Future<Result<PagedResult<Tender>>> getTenders(TenderFilter filter, {int page = 1, int? pageSize});

  Future<Result<int>> countTenders(TenderFilter filter);

  /// İzlənən kateqoriyalar üzrə hələ bitməmiş ən yeni tenderlər.
  Future<Result<List<Tender>>> getRecommended({required int limit});

  Future<Result<Tender>> getTender(String id);

  /// Tenderin əlaqədar şəxslərini açır; açılan təşkilat günlük limitdən sayılır.
  Future<Result<ContactsAnswer>> openContacts(String id);

  Future<Result<TenderStats>> getStats();

  Future<Result<Set<String>>> getSavedIds();

  Future<Result<List<Tender>>> getSavedTenders();

  Future<Result<void>> setSaved(String id, {required bool saved});

  /// Xatırlatmanı açmaq tenderi seçilmişlərə də əlavə edir.
  Future<Result<void>> setReminder(String id, {required bool on});

  Future<Result<void>> requestHelp(HelpRequest request);
}
