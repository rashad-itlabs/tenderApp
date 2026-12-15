/// Sadə, UI-dan asılı olmayan yoxlamalar. Nəticə `true` olduqda dəyər düzgündür.
abstract final class Validators {
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static bool email(String v) => _email.hasMatch(v.trim());

  /// Qeydiyyat üçün serverin tələbi.
  static bool password(String v) => v.length >= 8 && v.length <= 128;

  static bool fullName(String v) => v.trim().split(RegExp(r'\s+')).where((e) => e.length > 1).length >= 2;

  static bool voen(String v) => RegExp(r'^\d{10}$').hasMatch(v);

  /// +994-dən sonrakı 9 rəqəm (operator kodu 10, 50, 51, 55, 60, 70, 77, 99).
  static bool phone(String digits9) =>
      RegExp(r'^(10|50|51|55|60|70|77|99)\d{7}$').hasMatch(digits9.replaceAll(RegExp(r'\D'), ''));

  /// 0..4 — şifrənin gücü.
  static int passwordStrength(String v) {
    if (v.isEmpty) return 0;
    var score = 0;
    if (v.length >= 8) score++;
    if (v.length >= 12) score++;
    if (RegExp(r'[A-ZƏÖÜĞŞÇİ]').hasMatch(v) && RegExp(r'[a-zəöüğşçı]').hasMatch(v)) score++;
    if (RegExp(r'\d').hasMatch(v) && RegExp(r'[^\w]').hasMatch(v)) score++;
    return score.clamp(1, 4);
  }
}
