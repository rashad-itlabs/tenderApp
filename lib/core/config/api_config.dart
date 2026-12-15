/// Server ünvanı və iş rejimi. Build zamanı dəyişdirilir:
///
///     flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
///     flutter run --dart-define=USE_MOCKS=true
abstract final class ApiConfig {
  static const baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://tender.az');

  /// `true` — servislər serverə qoşulmur, nümunə məlumat qaytarır (testlər, dizayn).
  static const useMocks = bool.fromEnvironment('USE_MOCKS');

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 30);

  /// Splash ekranında sessiyanın yoxlanması uzanmasın.
  static const restoreTimeout = Duration(seconds: 8);

  /// Tender detalı ilk dəfə açılanda server onu etender.gov.az-dan oxuyur.
  static const tenderTimeout = Duration(seconds: 60);
}
