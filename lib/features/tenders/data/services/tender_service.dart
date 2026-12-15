import '../../../../core/models/paged_result.dart';
import '../models/tender_model.dart';

/// Tender API-si ilə əlaqə. Hazırda [MockTenderService] istifadə olunur;
/// backend hazır olanda `RemoteTenderService` yazılıb DI-da əvəz ediləcək.
abstract interface class TenderService {
  /// `GET /tenders`
  Future<PagedResult<TenderModel>> fetchTenders(Map<String, String> query);

  /// `GET /tenders/count`
  Future<int> countTenders(Map<String, String> query);

  /// `GET /tenders/{id}`
  Future<TenderModel> fetchTender(String id);

  /// `GET /tenders/stats`
  Future<TenderStatsModel> fetchStats();

  /// `GET /me/saved-tenders/ids`
  Future<List<String>> fetchSavedIds();

  /// `GET /me/saved-tenders`
  Future<List<TenderModel>> fetchSavedTenders();

  /// `PUT|DELETE /me/saved-tenders/{id}`
  Future<void> setSaved(String id, {required bool saved});

  /// `GET /me/followed-tenders/{id}`
  Future<bool> fetchFollowed(String id);

  /// `PUT|DELETE /me/followed-tenders/{id}`
  Future<void> setFollowed(String id, {required bool followed});
}
