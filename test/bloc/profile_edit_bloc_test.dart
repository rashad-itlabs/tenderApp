import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/core/utils/field_error.dart';
import 'package:tender/features/profile/domain/entities/contact_code.dart';
import 'package:tender/features/profile/presentation/bloc/edit/profile_edit_bloc.dart';

import '../helpers/fakes.dart';

const _phone = ContactCode(
  channel: ContactChannel.phone,
  to: '+994 (55) 111-22-33',
  validFor: Duration(minutes: 5),
  resendAfter: Duration(minutes: 1),
);
const _email = ContactCode(
  channel: ContactChannel.email,
  to: 'yeni@sirket.az',
  validFor: Duration(minutes: 15),
  resendAfter: Duration(minutes: 1),
);

void main() {
  late FakeProfileRepository repo;

  setUp(() => repo = FakeProfileRepository());

  for (final stored in ['+994501234567', '+994 (50) 123-45-67', '0501234567']) {
    blocTest<ProfileEditBloc, ProfileEditState>(
      'saytda "$stored" yazılmış nömrə dəyişməyibsə, kod istənilmir',
      build: () => ProfileEditBloc(repo, testUser.copyWith(phone: stored)),
      act: (b) => b
        ..add(const ProfileEditPhoneChanged('(50) 123-45-67'))
        ..add(const ProfileEditSubmitted()),
      verify: (b) {
        expect(repo.asked, isEmpty);
        expect(repo.saved, [testUser.fullName]);
        expect(b.state.status, FormStatus.success);
      },
    );
  }

  blocTest<ProfileEditBloc, ProfileEditState>(
    'yeni nömrəyə əvvəlcə kod gedir, hələ heç nə yazılmır',
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b
      ..add(const ProfileEditPhoneChanged('(55) 111-22-33'))
      ..add(const ProfileEditSubmitted()),
    verify: (b) {
      expect(repo.asked, [(ContactChannel.phone, '+994551112233')]);
      expect(repo.saved, isEmpty);
      expect(b.state.codeSent?.value.to, '+994 (55) 111-22-33');
      expect(b.state.status, FormStatus.initial);
    },
  );

  blocTest<ProfileEditBloc, ProfileEditState>(
    'nömrə təsdiqlənəndən sonra qalan məlumatlar yazılır',
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b
      ..add(const ProfileEditPhoneChanged('(55) 111-22-33'))
      ..add(const ProfileEditFullNameChanged('Yeni Ad'))
      ..add(const ProfileEditCodeConfirmed(_phone)),
    verify: (b) {
      expect(repo.saved, ['Yeni Ad']);
      expect((b.state.status, b.state.phoneChanged), (FormStatus.success, false));
    },
  );

  blocTest<ProfileEditBloc, ProfileEditState>(
    'təsdiqdən sonra yazılma alınmasa, təkrar cəhd kod istəmir',
    setUp: () => repo.updateResult = const Err(Failure(FailureCode.network)),
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) async {
      b
        ..add(const ProfileEditPhoneChanged('(55) 111-22-33'))
        ..add(const ProfileEditCodeConfirmed(_phone));
      await pumpEventQueue();
      expect(b.state.status, FormStatus.failure);
      b.add(const ProfileEditSubmitted());
    },
    verify: (_) {
      expect(repo.asked, isEmpty);
      expect(repo.saved, hasLength(2));
    },
  );

  blocTest<ProfileEditBloc, ProfileEditState>(
    'kod göndərilməsə, pəncərə açılmır',
    setUp: () => repo.codeResults[ContactChannel.phone] = const Err(Failure(FailureCode.rejected, 'Nömrə başqa hesabdadır')),
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b
      ..add(const ProfileEditPhoneChanged('(55) 111-22-33'))
      ..add(const ProfileEditSubmitted()),
    verify: (b) {
      expect((b.state.codeSent, b.state.failure?.value.message), (null, 'Nömrə başqa hesabdadır'));
      expect(repo.saved, isEmpty);
    },
  );

  blocTest<ProfileEditBloc, ProfileEditState>(
    'yanlış nömrə göndərilmir',
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b
      ..add(const ProfileEditPhoneChanged('(50) 12'))
      ..add(const ProfileEditSubmitted()),
    verify: (b) {
      expect(repo.asked, isEmpty);
      expect(repo.saved, isEmpty);
      expect(b.state.phoneError, FieldError.phone);
    },
  );

  for (final typed in ['eli@sirket.az', ' Eli@Sirket.AZ ']) {
    blocTest<ProfileEditBloc, ProfileEditState>(
      'e-poçt "$typed" hesabdakı ünvandırsa, məktub getmir',
      build: () => ProfileEditBloc(repo, testUser),
      act: (b) => b
        ..add(ProfileEditEmailChanged(typed))
        ..add(const ProfileEditSubmitted()),
      verify: (b) {
        expect(repo.asked, isEmpty);
        expect(b.state.status, FormStatus.success);
      },
    );
  }

  blocTest<ProfileEditBloc, ProfileEditState>(
    'yeni ünvana əvvəlcə kod gedir: kiçik hərflərlə, boşluqsuz',
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b
      ..add(const ProfileEditEmailChanged(' Yeni@Sirket.az '))
      ..add(const ProfileEditSubmitted()),
    verify: (b) {
      expect(repo.asked, [(ContactChannel.email, 'yeni@sirket.az')]);
      expect(repo.saved, isEmpty);
      expect(b.state.codeSent?.value.channel, ContactChannel.email);
    },
  );

  blocTest<ProfileEditBloc, ProfileEditState>(
    'ünvan təsdiqlənəndən sonra qalan məlumatlar yazılır',
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b
      ..add(const ProfileEditEmailChanged('Yeni@Sirket.az'))
      ..add(const ProfileEditFullNameChanged('Yeni Ad'))
      ..add(const ProfileEditCodeConfirmed(_email)),
    verify: (b) {
      expect(repo.saved, ['Yeni Ad']);
      expect((b.state.status, b.state.emailChanged, b.state.savedEmail), (FormStatus.success, false, 'yeni@sirket.az'));
    },
  );

  blocTest<ProfileEditBloc, ProfileEditState>(
    'nömrə də, ünvan da dəyişibsə: əvvəl nömrənin kodu, sonra ünvanın, ən sonda yazılış',
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) async {
      b
        ..add(const ProfileEditPhoneChanged('(55) 111-22-33'))
        ..add(const ProfileEditEmailChanged('yeni@sirket.az'))
        ..add(const ProfileEditSubmitted());
      await pumpEventQueue();
      expect(b.state.codeSent?.value.channel, ContactChannel.phone);
      b.add(const ProfileEditCodeConfirmed(_phone));
      await pumpEventQueue();
      expect(b.state.codeSent?.value.channel, ContactChannel.email);
      expect(repo.saved, isEmpty);
      b.add(const ProfileEditCodeConfirmed(_email));
    },
    verify: (b) {
      expect(repo.asked, [(ContactChannel.phone, '+994551112233'), (ContactChannel.email, 'yeni@sirket.az')]);
      expect(repo.saved, [testUser.fullName]);
      expect(b.state.status, FormStatus.success);
    },
  );

  blocTest<ProfileEditBloc, ProfileEditState>(
    'ünvanın pəncərəsi bağlanıbsa, təkrar yadda saxlama nömrəyə yenə kod istəmir',
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) async {
      b
        ..add(const ProfileEditPhoneChanged('(55) 111-22-33'))
        ..add(const ProfileEditEmailChanged('yeni@sirket.az'))
        ..add(const ProfileEditSubmitted());
      await pumpEventQueue();
      b.add(const ProfileEditCodeConfirmed(_phone));
      await pumpEventQueue();
      repo.asked.clear();
      b.add(const ProfileEditSubmitted());
    },
    verify: (_) => expect(repo.asked, [(ContactChannel.email, 'yeni@sirket.az')]),
  );

  for (final typed in ['', 'eli@', 'eli sirket.az']) {
    blocTest<ProfileEditBloc, ProfileEditState>(
      'yanlış ünvan "$typed" göndərilmir',
      build: () => ProfileEditBloc(repo, testUser),
      act: (b) => b
        ..add(ProfileEditEmailChanged(typed))
        ..add(const ProfileEditSubmitted()),
      verify: (b) {
        expect(repo.asked, isEmpty);
        expect(repo.saved, isEmpty);
        expect(b.state.emailError, typed.isEmpty ? FieldError.required : FieldError.email);
      },
    );
  }

  blocTest<ProfileEditBloc, ProfileEditState>(
    'ünvan başqa hesabdadırsa, səbəb göstərilir, pəncərə açılmır',
    setUp: () => repo.codeResults[ContactChannel.email] =
        const Err(Failure(FailureCode.rejected, 'Bu e-poçt ünvanı artıq başqa hesabdadır.')),
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b
      ..add(const ProfileEditEmailChanged('yeni@sirket.az'))
      ..add(const ProfileEditSubmitted()),
    verify: (b) {
      expect((b.state.codeSent, b.state.failure?.value.message), (null, 'Bu e-poçt ünvanı artıq başqa hesabdadır.'));
      expect(repo.saved, isEmpty);
    },
  );

  blocTest<ProfileEditBloc, ProfileEditState>(
    'server xətası formanı bağlamır',
    setUp: () => repo.updateResult = const Err(Failure(FailureCode.network)),
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b.add(const ProfileEditSubmitted()),
    verify: (b) => expect(b.state.failure?.value.code, FailureCode.network),
  );
}
