typedef Json = Map<String, dynamic>;

/// Server cavabını təhlükəsiz oxumaq üçün: SQLite eyni sahəni bəzən rəqəm, bəzən mətn qaytarır.
extension JsonX on Json {
  /// Boş mətn `null` sayılır.
  String? text(String key) {
    final value = this[key];
    if (value == null) return null;
    final s = value.toString().trim();
    return s.isEmpty ? null : s;
  }

  double? number(String key) {
    final value = this[key];
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  int? integer(String key) => number(key)?.toInt();

  /// `true`, `1` və `"1"`.
  bool flag(String key) {
    final value = this[key];
    return value == true || value == 1 || value == '1';
  }

  Json? object(String key) => this[key] is Json ? this[key] as Json : null;

  List<Json> objects(String key) {
    final value = this[key];
    return value is List ? value.whereType<Json>().toList(growable: false) : const [];
  }
}
