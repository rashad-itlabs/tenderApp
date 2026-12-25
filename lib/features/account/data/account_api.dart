import '../../../core/errors/failure.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/server_language.dart';
import '../../../core/utils/json_x.dart';
import '../../tenders/data/models/category_names.dart';
import '../../tenders/domain/entities/tender_category.dart';
import 'account_model.dart';

/// Kabinet API-si. Paket, kateqoriya, ödəniş və bildiriş servisləri eyni cavabdan
/// istifadə edir, ona görə eyni vaxtda gedən sorğular birləşdirilir.
class AccountApi {
  AccountApi(this._api, [this._language]);

  final ApiClient _api;
  final ServerLanguage? _language;
  Future<AccountModel>? _inFlight;

  Future<AccountModel> fetch() => _inFlight ??= _load().whenComplete(() => _inFlight = null);

  Future<AccountModel> _load() async => AccountModel.fromJson(await _api.get('/api/mobile/account'));

  /// `POST /api/user/profile` bütün sahələri birdən yazır: verilməyənlər serverdəki
  /// cari dəyəri ilə göndərilir ki, silinməsin. Nömrə və e-poçt yalnız kodla dəyişir:
  /// server burada başqa nömrəni rədd edir (409), e-poçtu isə qəbul etmir.
  Future<void> updateProfile({
    String? fullName,
    String? companyName,
    Iterable<CategoryCode>? categories,
  }) async {
    final current = await _load();
    await _api.post('/api/user/profile', body: {
      'full_name': fullName ?? current.user.fullName,
      'company_name': companyName ?? current.user.companyName,
      'phone': current.user.phone,
      'categories': CategoryNames.join(categories ?? current.watched),
    });
  }

  /// `POST /api/user/phone/code`, `POST /api/user/email/code`. [kind]: `phone` və ya `email`.
  Future<Json> requestCode(String kind, String to) => _api.post('/api/user/$kind/code', body: {kind: to});

  /// `POST /api/user/phone`, `POST /api/user/email`. Nəticə — hesabın yeni nömrəsi və ya ünvanı.
  Future<String> confirmCode(String kind, String code) async {
    final json = await _api.post('/api/user/$kind', body: {'code': code});
    return json.text(kind) ?? (throw const AppException(FailureCode.server));
  }

  /// `GET /api/account/delete`: silməkdən əvvəl göstərilən siyahılar və ya niyə silmək olmaz.
  Future<Json> fetchDeletion() => _api.get('/api/account/delete', query: _language?.query);

  /// `POST /api/account/delete`: hesabı bağlayır, bütün cihazlarda sessiyalar bitir.
  Future<Json> deleteAccount(String password) =>
      _api.post('/api/account/delete', query: _language?.query, body: {'password': password});

  /// `POST /api/user/test-email`
  Future<void> sendTestEmail() => _api.post('/api/user/test-email');
}
