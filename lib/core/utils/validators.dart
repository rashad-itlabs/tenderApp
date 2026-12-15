/// Sadə, UI-dan asılı olmayan yoxlamalar. Nəticə `true` olduqda dəyər düzgündür.
abstract final class Validators {
  static final _email = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  static bool email(String v) => _email.hasMatch(v.trim());

  static bool password(String v) => v.length >= 6;

  static bool fullName(String v) => v.trim().split(RegExp(r'\s+')).where((e) => e.length > 1).length >= 2;

  static bool voen(String v) => RegExp(r'^\d{10}$').hasMatch(v);

  /// +994-dən sonrakı 9 rəqəm (operator kodu 10, 50, 51, 55, 60, 70, 77, 99).
  static bool phone(String digits9) =>
      RegExp(r'^(10|50|51|55|60|70|77|99)\d{7}$').hasMatch(digits9.replaceAll(RegExp(r'\D'), ''));

  /// 0..4 — şifrənin gücü.
  static int passwordStrength(String v) {
    if (v.isEmpty) return 0;
    var score = 0;
    if (v.length >= 6) score++;
    if (v.length >= 10) score++;
    if (RegExp(r'[A-ZƏÖÜĞŞÇİ]').hasMatch(v) && RegExp(r'[a-zəöüğşçı]').hasMatch(v)) score++;
    if (RegExp(r'\d').hasMatch(v) && RegExp(r'[^\w]').hasMatch(v)) score++;
    return score.clamp(1, 4);
  }

  /// Luhn alqoritmi ilə kart nömrəsi.
  static bool cardNumber(String v) {
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 16 || digits.length > 19) return false;
    var sum = 0;
    var alt = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var n = int.parse(digits[i]);
      if (alt) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alt = !alt;
    }
    return sum % 10 == 0;
  }

  /// "MM/YY" formatında, keçmişdə olmayan tarix.
  static bool cardExpiry(String v, {DateTime? now}) {
    final m = RegExp(r'^(\d{2})\s*/\s*(\d{2})$').firstMatch(v.trim());
    if (m == null) return false;
    final month = int.parse(m.group(1)!);
    final year = 2000 + int.parse(m.group(2)!);
    if (month < 1 || month > 12) return false;
    final ref = now ?? DateTime.now();
    final endOfMonth = DateTime(year, month + 1);
    return endOfMonth.isAfter(ref);
  }

  static bool cvv(String v) => RegExp(r'^\d{3,4}$').hasMatch(v);
}
