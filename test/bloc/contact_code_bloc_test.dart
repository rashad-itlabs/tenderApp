import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/profile/domain/entities/contact_code.dart';
import 'package:tender/features/profile/presentation/bloc/contact_code/contact_code_bloc.dart';

import '../helpers/fakes.dart';

const _sent = ContactCode(
  channel: ContactChannel.phone,
  to: '+994 (55) 111-22-33',
  validFor: Duration(minutes: 5),
  resendAfter: Duration(minutes: 1),
);
const _resendable = ContactCode(
  channel: ContactChannel.phone,
  to: '+994 (55) 111-22-33',
  validFor: Duration(minutes: 4),
  resendAfter: Duration.zero,
);
const _letter = ContactCode(
  channel: ContactChannel.email,
  to: 'yeni@sirket.az',
  validFor: Duration(minutes: 15),
  resendAfter: Duration.zero,
);

void main() {
  late FakeProfileRepository repo;

  setUp(() => repo = FakeProfileRepository());

  blocTest<ContactCodeBloc, ContactCodeState>(
    '6-cı rəqəmdən sonra kod özü yoxlanılır',
    build: () => ContactCodeBloc(repo, _sent),
    act: (b) => b
      ..add(const ContactCodeChanged('12345'))
      ..add(const ContactCodeChanged('123456')),
    verify: (b) {
      expect(repo.codes, [(ContactChannel.phone, '123456')]);
      expect(b.state.confirmed, isTrue);
    },
  );

  blocTest<ContactCodeBloc, ContactCodeState>(
    'yarımçıq kod göndərilmir',
    build: () => ContactCodeBloc(repo, _sent),
    act: (b) => b
      ..add(const ContactCodeChanged('12345'))
      ..add(const ContactCodeSubmitted()),
    verify: (_) => expect(repo.codes, isEmpty),
  );

  blocTest<ContactCodeBloc, ContactCodeState>(
    'yanlış kod silinir, səbəb yeni rəqəmə qədər görünür',
    setUp: () => repo.confirmResult = const Err(Failure(FailureCode.rejected, 'Kod yanlışdır. Qalan cəhd: 4')),
    build: () => ContactCodeBloc(repo, _sent),
    act: (b) async {
      b.add(const ContactCodeChanged('111111'));
      await pumpEventQueue();
      expect((b.state.code, b.state.failure?.message), ('', 'Kod yanlışdır. Qalan cəhd: 4'));
      expect((b.state.confirmed, b.state.canResend, b.state.secondsLeft), (false, false, 300));
      b.add(const ContactCodeChanged('2'));
    },
    verify: (b) => expect(b.state.failure, isNull),
  );

  blocTest<ContactCodeBloc, ContactCodeState>(
    'internet kəsiləndə yazılmış kod qalır',
    setUp: () => repo.confirmResult = const Err(Failure(FailureCode.network)),
    build: () => ContactCodeBloc(repo, _sent),
    act: (b) => b.add(const ContactCodeChanged('123456')),
    verify: (b) => expect((b.state.code, b.state.canSubmit), ('123456', true)),
  );

  for (final code in [FailureCode.otpExpired, FailureCode.otpAttempts]) {
    blocTest<ContactCodeBloc, ContactCodeState>(
      '${code.name}: yeni kodu gözləmədən istəmək olar',
      setUp: () => repo.confirmResult = Err(Failure(code)),
      build: () => ContactCodeBloc(repo, _sent),
      act: (b) => b.add(const ContactCodeChanged('123456')),
      verify: (b) => expect((b.state.isExpired, b.state.canResend), (true, true)),
    );
  }

  blocTest<ContactCodeBloc, ContactCodeState>(
    'bir dəqiqə keçməmiş yeni kod istənilmir',
    build: () => ContactCodeBloc(repo, _sent),
    act: (b) => b.add(const ContactCodeResent()),
    verify: (_) => expect(repo.asked, isEmpty),
  );

  blocTest<ContactCodeBloc, ContactCodeState>(
    'yeni kod eyni nömrəyə gedir və vaxt təzələnir',
    setUp: () => repo.codeResults[ContactChannel.phone] = const Ok(_sent),
    build: () => ContactCodeBloc(repo, _resendable),
    act: (b) => b
      ..add(const ContactCodeChanged('12'))
      ..add(const ContactCodeResent()),
    verify: (b) {
      expect(repo.asked, [(ContactChannel.phone, '+994 (55) 111-22-33')]);
      expect((b.state.code, b.state.secondsLeft, b.state.resendSecondsLeft), ('', 300, 60));
    },
  );

  blocTest<ContactCodeBloc, ContactCodeState>(
    'e-poçt kodu ünvanın kanalı ilə yoxlanılır',
    build: () => ContactCodeBloc(repo, _letter),
    act: (b) => b.add(const ContactCodeChanged('654321')),
    verify: (b) {
      expect(repo.codes, [(ContactChannel.email, '654321')]);
      expect(b.state.confirmed, isTrue);
    },
  );

  blocTest<ContactCodeBloc, ContactCodeState>(
    'yeni məktub eyni ünvana gedir, vaxt 15 dəqiqədən başlayır',
    build: () => ContactCodeBloc(repo, _letter),
    act: (b) => b.add(const ContactCodeResent()),
    verify: (b) {
      expect(repo.asked, [(ContactChannel.email, 'yeni@sirket.az')]);
      expect((b.state.to, b.state.secondsLeft), ('yeni@sirket.az', 900));
    },
  );

  blocTest<ContactCodeBloc, ContactCodeState>(
    'vaxt saniyə-saniyə azalır',
    build: () => ContactCodeBloc(repo, _sent),
    act: (b) => b.add(const ContactCodeStarted()),
    wait: const Duration(milliseconds: 1200),
    verify: (b) {
      expect(b.state.secondsLeft, inInclusiveRange(297, 299));
      expect(b.state.resendSecondsLeft, inInclusiveRange(57, 59));
    },
  );
}
