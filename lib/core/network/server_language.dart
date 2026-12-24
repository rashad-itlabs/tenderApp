/// Serverin hazır mətnləri (`message`, siyahılar) tətbiqin dilində gəlsin deyə sorğuya `?lang=` əlavə edir.
class ServerLanguage {
  const ServerLanguage(this._current);

  /// Tətbiqin indiki dili: `az`, `ru`, `en`.
  final String Function() _current;

  /// Serverdə ingiliscə yoxdur: onda dil göndərilmir, müştərinin saytda seçdiyi dil qalır.
  Map<String, String>? get query => switch (_current()) {
        'en' => null,
        final code => {'lang': code},
      };
}
