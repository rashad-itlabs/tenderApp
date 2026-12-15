import 'package:intl/intl.dart';

/// Rəqəm və tarix formatları dildən asılı deyil (saytdakı kimi).
abstract final class Formatters {
  static final _money = NumberFormat('#,##0', 'en_US');
  static final _money2 = NumberFormat('#,##0.00', 'en_US');
  static final _date = DateFormat('dd.MM.yyyy', 'en_US');
  static final _dateTime = DateFormat('dd.MM.yyyy · HH:mm', 'en_US');
  static final _short = DateFormat('dd.MM · HH:mm', 'en_US');
  static final _time = DateFormat('HH:mm', 'en_US');

  /// 124500 → "124,500"
  static String amount(num value) => _money.format(value);

  /// 124500 → "124,500 ₼"
  static String money(num value) => '${_money.format(value)} ₼';

  /// 149 → "149.00"
  static String amount2(num value) => _money2.format(value);

  static String date(DateTime d) => _date.format(d);

  static String dateTime(DateTime d) => _dateTime.format(d);

  static String shortDateTime(DateTime d) => _short.format(d);

  static String time(DateTime d) => _time.format(d);

  static String twoDigits(int v) => v.toString().padLeft(2, '0');

  /// 272 saniyə → "04:32"
  static String mmss(int seconds) => '${twoDigits(seconds ~/ 60)}:${twoDigits(seconds % 60)}';

  /// "Rashad Aliyev" → "RA", "Rəşad Əliyev" → "RƏ"
  static String initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    final first = parts.first.characters1;
    final last = parts.length > 1 ? parts.last.characters1 : '';
    return (first + last).toUpperCase();
  }

  /// "+994501234567" → "+994 (50) ***-**-67"
  static String maskPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 12) return phone;
    final op = digits.substring(3, 5);
    final tail = digits.substring(digits.length - 2);
    return '+994 ($op) ***-**-$tail';
  }

  /// "501234567" → "(50) 123-45-67"
  static String localPhone(String digits9) {
    final d = digits9.replaceAll(RegExp(r'\D'), '');
    if (d.length != 9) return digits9;
    return '(${d.substring(0, 2)}) ${d.substring(2, 5)}-${d.substring(5, 7)}-${d.substring(7)}';
  }

  /// "Dövlət Satınalmaları Agentliyi" → "DSA"
  static String abbreviation(String name, {int max = 3}) {
    final words = name
        .replaceAll(RegExp(r'[“”"«»]'), '')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 1)
        .take(max);
    return words.map((w) => w.characters1).join().toUpperCase();
  }
}

extension on String {
  /// Birinci simvol (Azərbaycan hərfləri tək kod nöqtəsidir).
  String get characters1 => isEmpty ? '' : String.fromCharCode(runes.first);
}
