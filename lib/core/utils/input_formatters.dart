import 'package:flutter/services.dart';

String _digits(String v, int max) {
  final d = v.replaceAll(RegExp(r'\D'), '');
  return d.length > max ? d.substring(0, max) : d;
}

TextEditingValue _value(String text) =>
    TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));

/// 9 rəqəm → "(50) 123-45-67".
class AzPhoneInputFormatter extends TextInputFormatter {
  const AzPhoneInputFormatter();

  static String format(String input) {
    final d = _digits(input, 9);
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i == 0) b.write('(');
      b.write(d[i]);
      if (i == 1 && d.length > 2) b.write(') ');
      if ((i == 4 && d.length > 5) || (i == 6 && d.length > 7)) b.write('-');
    }
    return b.toString();
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // Silmə zamanı ayırıcı simvolda ilişib qalmasın.
    if (newValue.text.length < oldValue.text.length &&
        _digits(newValue.text, 9) == _digits(oldValue.text, 9)) {
      final d = _digits(oldValue.text, 9);
      return _value(format(d.isEmpty ? '' : d.substring(0, d.length - 1)));
    }
    return _value(format(newValue.text));
  }
}

/// "4169 7388 1234 2481"
class CardNumberInputFormatter extends TextInputFormatter {
  const CardNumberInputFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final d = _digits(newValue.text, 19);
    final b = StringBuffer();
    for (var i = 0; i < d.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(d[i]);
    }
    return _value(b.toString());
  }
}

/// "08 / 28"
class CardExpiryInputFormatter extends TextInputFormatter {
  const CardExpiryInputFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var d = _digits(newValue.text, 4);
    if (newValue.text.length < oldValue.text.length && d == _digits(oldValue.text, 4) && d.isNotEmpty) {
      d = d.substring(0, d.length - 1);
    }
    return _value(d.length > 2 ? '${d.substring(0, 2)} / ${d.substring(2)}' : d);
  }
}
