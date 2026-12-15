/// Serverin vaxt sətirləri ("2026-12-28 17:00[:00]") saat qurşağı göstərmir.
/// Hansı sahənin Bakı vaxtı, hansının UTC olduğu docs/MOBILE-API.md-dədir.
abstract final class ServerTime {
  /// Azərbaycanda yay vaxtı yoxdur.
  static const _bakuOffset = Duration(hours: 4);

  /// Tender tarixləri və abunəlik müddəti.
  static DateTime? baku(Object? raw) => _parse(raw)?.subtract(_bakuOffset).toLocal();

  /// Jurnal vaxtları: `last_check`, `created_at`, `approved_at`.
  static DateTime? utc(Object? raw) => _parse(raw)?.toLocal();

  static DateTime? _parse(Object? raw) {
    final text = raw?.toString().trim().replaceFirst(' ', 'T') ?? '';
    if (text.length < 10) return null;
    final d = DateTime.tryParse(text);
    return d == null ? null : DateTime.utc(d.year, d.month, d.day, d.hour, d.minute, d.second);
  }
}
