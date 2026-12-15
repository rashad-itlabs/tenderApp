import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/core/utils/field_error.dart';
import 'package:tender/features/auth/presentation/bloc/register/register_bloc.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeAuthRepository repo;

  setUp(() => repo = FakeAuthRepository());

  blocTest<RegisterBloc, RegisterState>(
    '10 rəqəmli VÖEN avtomatik yoxlanılır və şirkət adı doldurulur',
    build: () => RegisterBloc(repo),
    act: (b) => b.add(const RegisterVoenChanged('1402715001')),
    verify: (b) {
      expect(repo.lookups, ['1402715001']);
      expect(b.state.voenStatus, VoenStatus.verified);
      expect(b.state.companyName, '“Bakı İnşaat Qrupu” MMC');
      expect(b.state.voenError, isNull);
    },
  );

  blocTest<RegisterBloc, RegisterState>(
    'tapılmayan VÖEN sahə xətası verir',
    build: () {
      repo.voenResult = const Err(Failure(FailureCode.voenNotFound));
      return RegisterBloc(repo);
    },
    act: (b) => b.add(const RegisterVoenChanged('0000000000')),
    verify: (b) {
      expect(b.state.voenStatus, VoenStatus.notFound);
      expect(b.state.voenError, FieldError.voenNotFound);
      expect(b.state.failure, isNull);
    },
  );

  blocTest<RegisterBloc, RegisterState>(
    'bütün sahələr düzgündürsə bilet qaytarılır',
    build: () => RegisterBloc(repo),
    act: (b) async {
      b
        ..add(const RegisterFullNameChanged('Rashad Aliyev'))
        ..add(const RegisterVoenChanged('1402715001'))
        ..add(const RegisterEmailChanged('eli@sirket.az'))
        ..add(const RegisterPhoneChanged('(50) 123-45-67'))
        ..add(const RegisterPasswordChanged('Secret12!'));
      await Future<void>.delayed(Duration.zero);
      b.add(const RegisterSubmitted());
    },
    verify: (b) {
      expect(b.state.status, FormStatus.success);
      expect(b.state.phone, '501234567');
      expect(b.state.ticket?.email, 'eli@sirket.az');
      expect(b.state.ticket?.maskedPhone, '+994 (50) ***-**-67');
    },
  );
}
