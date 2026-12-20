import '../../../../core/models/paged_result.dart';
import '../../domain/entities/help_request.dart';
import '../../domain/entities/tender_contacts.dart';
import '../../domain/entities/tender_filter.dart';
import '../models/tender_model.dart';

/// Tender API-si. Paketi olmayan istifadəçi üçün server nümunə sətirlər qaytarır
/// (`locked: true`); servis onları göstərmir, `subscriptionRequired` xətası atır.
abstract interface class TenderService {
  /// `GET /api/tenders`
  Future<PagedResult<TenderModel>> fetchTenders(TenderFilter filter, {required int page, required int pageSize});

  /// Filtrə uyğun tenderlərin sayı (paketsiz də real ədəddir).
  Future<int> countTenders(TenderFilter filter);

  /// `GET /api/user/matching-tenders` — izlənən kateqoriyalar üzrə ən yenilər.
  Future<List<TenderModel>> fetchMatching({required int limit});

  /// `GET /api/mobile/tenders/{id}`
  Future<TenderModel> fetchTender(String id);

  /// `POST /api/contacts/open` — tenderin əlaqədar şəxsləri. Server açılan təşkilatı
  /// günlük limitdən sayır, ona görə yalnız istifadəçi düyməyə basanda çağırılır.
  Future<ContactsAnswer> openContacts(String id);

  /// `GET /api/stats` və aktiv/təcili sayları
  Future<TenderStatsModel> fetchStats();

  /// `GET /api/user/saved-tenders/ids`
  Future<List<String>> fetchSavedIds();

  /// `GET /api/user/saved-tenders`
  Future<List<TenderModel>> fetchSavedTenders();

  /// `POST|DELETE /api/user/saved-tenders/{id}`
  Future<void> setSaved(String id, {required bool saved});

  /// `PATCH /api/user/saved-tenders/{id}` — xatırlatma yalnız seçilmiş tenderdə olur.
  Future<void> setReminder(String id, {required bool on});

  /// `POST /api/tenders/{id}/help-request`
  Future<void> requestHelp(HelpRequest request);
}
