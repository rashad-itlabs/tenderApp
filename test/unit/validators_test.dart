import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/utils/formatters.dart';
import 'package:tender/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email('eli@sirket.az'), isTrue);
      expect(Validators.email(' eli@sirket.az '), isTrue);
      expect(Validators.email('eli@'), isFalse);
      expect(Validators.email('sirket.az'), isFalse);
    });

    test('VÖEN — 10 rəqəm', () {
      expect(Validators.voen('1402715001'), isTrue);
      expect(Validators.voen('140271500'), isFalse);
      expect(Validators.voen('14027150AB'), isFalse);
    });

    test('mobil nömrə operator kodu ilə', () {
      expect(Validators.phone('501234567'), isTrue);
      expect(Validators.phone('(50) 123-45-67'), isTrue);
      expect(Validators.phone('121234567'), isFalse);
      expect(Validators.phone('50123456'), isFalse);
    });

    test('kart nömrəsi Luhn ilə', () {
      expect(Validators.cardNumber('4242 4242 4242 4242'), isTrue);
      expect(Validators.cardNumber('4242 4242 4242 4241'), isFalse);
      expect(Validators.cardNumber('4242'), isFalse);
    });

    test('kartın son tarixi', () {
      final now = DateTime(2026, 12, 12);
      expect(Validators.cardExpiry('12 / 26', now: now), isTrue);
      expect(Validators.cardExpiry('11/26', now: now), isFalse);
      expect(Validators.cardExpiry('13/30', now: now), isFalse);
    });

    test('şifrənin gücü', () {
      expect(Validators.passwordStrength(''), 0);
      expect(Validators.passwordStrength('abcdef'), 1);
      expect(Validators.passwordStrength('Abcdef12!xyz'), 4);
    });
  });

  group('Formatters', () {
    test('məbləğ', () {
      expect(Formatters.money(124500), '124,500 ₼');
      expect(Formatters.amount2(149), '149.00');
    });

    test('baş hərflər və abreviatura', () {
      expect(Formatters.initials('Rashad Aliyev'), 'RA');
      expect(Formatters.initials('Rəşad Əliyev'), 'RƏ');
      expect(Formatters.abbreviation('Dövlət Satınalmaları Agentliyi'), 'DSA');
    });

    test('nömrənin maskalanması', () {
      expect(Formatters.maskPhone('+994501234567'), '+994 (50) ***-**-67');
      expect(Formatters.mmss(272), '04:32');
    });
  });
}
