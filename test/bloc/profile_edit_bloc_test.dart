import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/core/utils/field_error.dart';
import 'package:tender/features/profile/domain/repositories/profile_repository.dart';
import 'package:tender/features/profile/presentation/bloc/edit/profile_edit_bloc.dart';

import '../helpers/fakes.dart';

class _FakeProfileRepository implements ProfileRepository {
  Result<void> result = const Ok(null);
  final phones = <String>[];

  @override
  Future<Result<void>> update({required String fullName, required String companyName, required String phone}) async {
    phones.add(phone);
    return result;
  }

  @override
  Future<Result<void>> sendTestEmail() async => const Ok(null);
}

void main() {
  late _FakeProfileRepository repo;

  setUp(() => repo = _FakeProfileRepository());

  for (final stored in ['+994501234567', '+994 (50) 123-45-67', '0501234567']) {
    blocTest<ProfileEditBloc, ProfileEditState>(
      'saytda "$stored" yazılmış nömrə eyni formatda göndərilir',
      build: () => ProfileEditBloc(repo, testUser.copyWith(phone: stored)),
      act: (b) => b.add(const ProfileEditSubmitted()),
      verify: (b) {
        expect(repo.phones, ['+994501234567']);
        expect(b.state.status, FormStatus.success);
      },
    );
  }

  blocTest<ProfileEditBloc, ProfileEditState>(
    'yanlış nömrə göndərilmir',
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b
      ..add(const ProfileEditPhoneChanged('(50) 12'))
      ..add(const ProfileEditSubmitted()),
    verify: (b) {
      expect(repo.phones, isEmpty);
      expect(b.state.phoneError, FieldError.phone);
    },
  );

  blocTest<ProfileEditBloc, ProfileEditState>(
    'server xətası formanı bağlamır',
    setUp: () => repo.result = const Err(Failure(FailureCode.network)),
    build: () => ProfileEditBloc(repo, testUser),
    act: (b) => b.add(const ProfileEditSubmitted()),
    verify: (b) => expect(b.state.failure?.value.code, FailureCode.network),
  );
}
