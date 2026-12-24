abstract final class AppConstants {
  static const supportEmail = 'info@tender.az';

  /// `pubspec.yaml`-dakı `version`-un adı (`+` işarəsinə qədər); test ikisinin eyni olmasını yoxlayır.
  static const appVersion = '1.0.0';

  /// Nümunə rejimində (USE_MOCKS) servislərin süni gecikməsi.
  static const mockLatency = Duration(milliseconds: 650);

  static const pageSize = 10;
  static const otpLength = 6;
  static const otpLifetime = Duration(minutes: 5);
  static const otpResendCooldown = Duration(seconds: 60);
  static const searchDebounce = Duration(milliseconds: 350);

  /// Büdcə filtrinin yuxarı həddi; bu dəyər "500,000+" deməkdir.
  static const budgetFilterMax = 500000.0;
}
