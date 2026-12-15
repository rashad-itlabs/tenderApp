import '../../domain/entities/tender_category.dart';

/// Serverdə kateqoriyanın kodu yoxdur: API onu Azərbaycan dilindəki adı ilə tanıyır
/// (`GET /api/mobile/meta` → `categories`).
extension CategoryApiName on CategoryCode {
  String get apiName => switch (this) {
        CategoryCode.construction => 'Tikinti və Təmir',
        CategoryCode.it => 'İT və Proqram Təminatı',
        CategoryCode.medical => 'Tibb və Əczaçılıq',
        CategoryCode.transport => 'Nəqliyyat və Ehtiyat Hissələri',
        CategoryCode.food => 'Qida və Kənd Təsərrüfatı',
        CategoryCode.furniture => 'Mebel, Dəftərxana və Təsərrüfat',
        CategoryCode.security => 'Mühafizə və Təhlükəsizlik',
        CategoryCode.energy => 'Energetika və Kommunal',
        CategoryCode.services => 'Xidmətlər və Konsaltinq',
        CategoryCode.other => 'Digər Mallar və Xidmətlər',
      };
}

abstract final class CategoryNames {
  /// Tanınmayan ad — "Digər".
  static CategoryCode parse(Object? name) => tryParse(name) ?? CategoryCode.other;

  static CategoryCode? tryParse(Object? name) {
    final text = name?.toString().trim() ?? '';
    for (final code in CategoryCode.values) {
      if (code.apiName == text) return code;
    }
    return null;
  }

  /// Adların içində də vergül ola bilər; server bunu nəzərə alır.
  static String join(Iterable<CategoryCode> codes) => codes.map((c) => c.apiName).join(', ');
}
