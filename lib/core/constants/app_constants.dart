abstract final class AppConstants {
  static const portalUrl = 'https://etender.gov.az';
  static const supportEmail = 'info@tender.az';

  // TODO(backend): real WhatsApp nömrəsi ilə əvəz edin.
  static const supportWhatsappUrl = 'https://wa.me/994000000000';

  /// Mock service-lərin süni gecikməsi (real şəbəkəni təqlid edir).
  static const mockLatency = Duration(milliseconds: 650);

  static const pageSize = 10;
  static const otpLength = 6;
  static const otpLifetime = Duration(minutes: 5);
  static const searchDebounce = Duration(milliseconds: 350);

  /// Büdcə filtrinin yuxarı həddi; bu dəyər "500,000+" deməkdir.
  static const budgetFilterMax = 500000.0;
}
