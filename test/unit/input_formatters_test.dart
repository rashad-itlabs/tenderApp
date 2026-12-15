import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/utils/input_formatters.dart';

TextEditingValue _type(TextInputFormatter f, String old, String next) =>
    f.formatEditUpdate(TextEditingValue(text: old), TextEditingValue(text: next));

void main() {
  test('AZ telefon maskası', () {
    expect(AzPhoneInputFormatter.format('501234567'), '(50) 123-45-67');
    expect(AzPhoneInputFormatter.format('5012'), '(50) 12');
    expect(AzPhoneInputFormatter.format('50123456789'), '(50) 123-45-67');
  });

  test('telefon: ayırıcını silmək son rəqəmi silir', () {
    const f = AzPhoneInputFormatter();
    expect(_type(f, '(50) 123-', '(50) 123').text, '(50) 12');
  });
}
