import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/auth/domain/entities/user.dart';
import 'package:tender/features/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:tender/features/auth/presentation/bloc/restore/restore_bloc.dart';

import '../helpers/fakes.dart';

const _closed = AccountClosed(message: 'Bağlandı.', note: '20.01.2027 tarixində silinəcək.');

void main() {
  late FakeAuthRepository repo;

  setUp(() => repo = FakeAuthRepository());

  blocTest<AuthBloc, AuthState>(
    'silinmiş hesab: sessiya bağlanır, ekran oxunana qədər giriş açılmır',
    build: () => AuthBloc(repo),
    act: (b) async {
      await repo.updateUser(testUser);
      await pumpEventQueue();
      b.add(const AuthAccountDeleted(_closed));
      await pumpEventQueue();
      expect(repo.forgotten, 1);
      b.add(const AuthClosedSeen());
    },
    expect: () => const [
      AuthState.authenticated(testUser),
      AuthState.closed(_closed),
      AuthState.unauthenticated(),
    ],
  );

  blocTest<RestoreBloc, RestoreState>(
    'bərpa: serverin mətni ötürülür',
    build: () => RestoreBloc(repo),
    act: (b) => b.add(const RestoreSubmitted()),
    verify: (b) =>
        expect((b.state.status, b.state.restored?.value), (FormStatus.success, 'Hesabınız bərpa olundu.')),
  );

  for (final (code, signInAgain) in [
    (FailureCode.rejected, true),
    (FailureCode.rateLimited, false),
    (FailureCode.network, false),
  ]) {
    blocTest<RestoreBloc, RestoreState>(
      'bərpa alınmadı (${code.name}): ${signInAgain ? 'yenidən giriş lazımdır' : 'yenidən cəhd etmək olar'}',
      setUp: () => repo.restoreResult = Err(Failure(code)),
      build: () => RestoreBloc(repo),
      act: (b) => b.add(const RestoreSubmitted()),
      verify: (b) => expect((b.state.status, b.state.signInAgain), (FormStatus.failure, signInAgain)),
    );
  }
}
