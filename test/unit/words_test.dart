import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tender/features/faq/data/services/local_faq_service.dart';

const _languages = ['az', 'ru', 'en'];

Map<String, String> _words(String language) {
  final json = jsonDecode(File('lib/core/l10n/arb/app_$language.arb').readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final e in json.entries)
      if (!e.key.startsWith('@') && e.value is String) e.key: e.value as String,
  };
}

void main() {
  test('üç dildə eyni açarlar', () {
    final az = _words('az').keys.toSet();
    for (final language in _languages) {
      expect(_words(language).keys.toSet(), az, reason: language);
    }
  });

  test('olmayan imkan vəd edilmir: WhatsApp, 24/7, "rəsmi"', () {
    final promise = RegExp('whatsapp|24/7|rəsmi|официальн|official', caseSensitive: false);
    for (final language in _languages) {
      final found = [
        for (final e in _words(language).entries)
          if (promise.hasMatch(e.value)) e.key,
      ];
      expect(found, isEmpty, reason: language);
    }
  });

  test('suallar: hər dildə altı, mövzular eyni, WhatsApp yoxdur', () async {
    final topics = [for (final item in await const LocalFaqService().fetchFaq('az')) item.topic];
    expect(topics, hasLength(6));
    for (final language in _languages) {
      final items = await const LocalFaqService().fetchFaq(language);
      expect([for (final item in items) item.topic], topics, reason: language);
      for (final item in items) {
        expect('${item.question} ${item.answer}'.toLowerCase(), isNot(contains('whatsapp')), reason: language);
      }
    }
  });
}
