import 'dart:convert';

import '../domain/entities/payment.dart';

/// Sifarişi bankın səhifəsinə göndərən, özü-özünü göndərən HTML forma.
abstract final class CheckoutForm {
  static const _escape = HtmlEscape(HtmlEscapeMode.attribute);

  static String html(PaymentOrder order) {
    final inputs = [
      for (final MapEntry(:key, :value) in order.fields.entries)
        '<input type="hidden" name="${_escape.convert(key)}" value="${_escape.convert(value)}">',
    ].join();
    return '<!doctype html><html><head><meta charset="utf-8">'
        '<meta name="viewport" content="width=device-width, initial-scale=1"></head>'
        '<body><form id="f" method="post" action="${_escape.convert(order.actionUrl)}">$inputs</form>'
        '<script>document.getElementById("f").submit();</script></body></html>';
  }
}
