import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/core/utils/field_error.dart';
import 'package:tender/features/auth/domain/entities/user.dart';
import 'package:tender/features/profile/domain/entities/account_deletion.dart';
import 'package:tender/features/profile/presentation/bloc/deletion/account_deletion_bloc.dart';

import '../helpers/fakes.dart';

const _closed = AccountClosed(message: 'Bağlandı.', note: '20.01.2027 tarixində silinəcək.');

void main() {
  late FakeProfileRepository repo;

  setUp(() => repo = FakeProfileRepository());

  AccountDeletionBloc build() => AccountDeletionBloc(repo);

  /// Şifrə addımına qədər.
  Future<void> toPassword(AccountDeletionBloc b, {String password = 'secret12'}) async {
    b.add(const AccountDeletionStarted());
    await pumpEventQueue();
    b
      ..add(const AccountDeletionContinued())
      ..add(AccountDeletionPasswordChanged(password));
    await pumpEventQueue();
  }

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'siyahılar yüklənir, şifrə hələ istənilmir',
    build: build,
    act: (b) => b.add(const AccountDeletionStarted()),
    verify: (b) {
      expect((b.state.status, b.state.step), (LoadStatus.success, AccountDeletionStep.warning));
      expect(b.state.info?.erase, ['Profil']);
    },
  );

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'yüklənmədisə, təkrar cəhd olur',
    setUp: () => repo.deletions = [const Err(Failure(FailureCode.network)), ...repo.deletions],
    build: build,
    act: (b) async {
      b.add(const AccountDeletionStarted());
      await pumpEventQueue();
      expect((b.state.status, b.state.loadFailure?.code), (LoadStatus.failure, FailureCode.network));
      b.add(const AccountDeletionStarted());
    },
    verify: (b) => expect((b.state.status, b.state.info?.keep.length), (LoadStatus.success, 1)),
  );

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'boş şifrə göndərilmir',
    build: build,
    act: (b) async {
      await toPassword(b, password: '');
      expect(b.state.showErrors, isFalse);
      b.add(const AccountDeletionSubmitted());
    },
    verify: (b) {
      expect(repo.passwords, isEmpty);
      expect((b.state.showErrors, b.state.passwordError), (true, FieldError.required));
    },
  );

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'yanlış şifrə: səbəb yeni simvola qədər görünür, yenidən göndərmək olar',
    build: build,
    act: (b) async {
      await toPassword(b);
      b.add(const AccountDeletionSubmitted());
      await pumpEventQueue();
      expect((b.state.refusal, b.state.canSubmit, b.state.closed), ('Şifrə yanlışdır.', true, null));
      b.add(const AccountDeletionPasswordChanged('secret123'));
    },
    verify: (b) => expect((b.state.refusal, b.state.step), ('', AccountDeletionStep.password)),
  );

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'düzgün şifrə: hesab bağlandı, ikinci sorğu getmir',
    setUp: () => repo.deleteResult = const Ok(AccountDeleted(_closed)),
    build: build,
    act: (b) async {
      await toPassword(b);
      b.add(const AccountDeletionSubmitted());
      await pumpEventQueue();
      b.add(const AccountDeletionSubmitted());
    },
    verify: (b) {
      expect((b.state.closed, b.state.canSubmit), (_closed, false));
      expect(repo.passwords, ['secret12']);
    },
  );

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'cəhdlər bitib: düymə serverin dediyi qədər bağlıdır, səbəb silinmir',
    setUp: () => repo.deleteResult = const Ok(PasswordRefused('Gözləyin.', retryAfter: Duration(seconds: 2))),
    build: build,
    act: (b) async {
      await toPassword(b);
      b.add(const AccountDeletionSubmitted());
      await pumpEventQueue();
      expect((b.state.lockedSeconds, b.state.canSubmit), (2, false));
      b
        ..add(const AccountDeletionPasswordChanged('secret123'))
        ..add(const AccountDeletionSubmitted())
        ..add(const AccountDeletionBack())
        ..add(const AccountDeletionContinued());
      await pumpEventQueue();
      expect((b.state.refusal, repo.passwords.length), ('Gözləyin.', 1));
    },
    wait: const Duration(milliseconds: 3200),
    verify: (b) => expect((b.state.isLocked, b.state.refusal), (false, '')),
  );

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'komandaya üzv qoşulub: birinci ekran səbəbi göstərir və təzələnir',
    setUp: () => repo
      ..deletions = [
        ...repo.deletions,
        const Ok(AccountDeletion(refusal: DeletionRefusal.team, title: 'Olmaz', message: 'Üzvləri çıxarın.')),
      ]
      ..deleteResult = const Ok(
        DeletionBlocked(AccountDeletion(refusal: DeletionRefusal.team, message: 'Üzvləri çıxarın.')),
      ),
    build: build,
    act: (b) async {
      await toPassword(b);
      b.add(const AccountDeletionSubmitted());
    },
    verify: (b) {
      expect((b.state.step, b.state.password), (AccountDeletionStep.warning, ''));
      expect((b.state.info?.refusal, b.state.info?.title), (DeletionRefusal.team, 'Olmaz'));
    },
  );

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'səbəb göstərilibsə, təzələmənin xətası onu silmir',
    setUp: () => repo
      ..deletions = [...repo.deletions, const Err(Failure(FailureCode.network))]
      ..deleteResult = const Ok(DeletionBlocked(AccountDeletion(refusal: DeletionRefusal.other, message: 'Olmaz.'))),
    build: build,
    act: (b) async {
      await toPassword(b);
      b.add(const AccountDeletionSubmitted());
    },
    verify: (b) => expect((b.state.info?.message, b.state.status), ('Olmaz.', LoadStatus.success)),
  );

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'internet kəsilib: yazılmış şifrə qalır, xəta bildiriş kimi çıxır',
    setUp: () => repo.deleteResult = const Err(Failure(FailureCode.network)),
    build: build,
    act: (b) async {
      await toPassword(b);
      b.add(const AccountDeletionSubmitted());
    },
    verify: (b) {
      expect((b.state.failure?.value.code, b.state.refusal), (FailureCode.network, ''));
      expect((b.state.password, b.state.canSubmit), ('secret12', true));
    },
  );

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'siyahılara qayıdanda şifrə yaddaşda qalmır',
    build: build,
    act: (b) async {
      await toPassword(b);
      b.add(const AccountDeletionBack());
    },
    verify: (b) => expect((b.state.step, b.state.password), (AccountDeletionStep.warning, '')),
  );
}
