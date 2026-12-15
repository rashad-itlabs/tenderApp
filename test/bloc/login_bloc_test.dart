import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/core/utils/field_error.dart';
import 'package:tender/features/auth/domain/entities/user.dart';
import 'package:tender/features/auth/presentation/bloc/login/login_bloc.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeAuthRepository repo;

  setUp(() => repo = FakeAuthRepository());

  blocTest<LoginBloc, LoginState>(
    'yanlış sahələrlə göndəriş xətaları göstərir, sorğu getmir',
    build: () => LoginBloc(repo),
    act: (b) => b
      ..add(const LoginEmailChanged('eli@'))
      ..add(const LoginSubmitted()),
    skip: 1,
    expect: () => [
      isA<LoginState>()
          .having((s) => s.showErrors, 'showErrors', isTrue)
          .having((s) => s.emailError, 'emailError', FieldError.email)
          .having((s) => s.passwordError, 'passwordError', FieldError.required)
          .having((s) => s.status, 'status', FormStatus.initial),
    ],
  );

  blocTest<LoginBloc, LoginState>(
    'düzgün məlumatla uğurlu giriş',
    build: () => LoginBloc(repo),
    act: (b) => b
      ..add(const LoginEmailChanged('eli@sirket.az'))
      ..add(const LoginPasswordChanged('secret1'))
      ..add(const LoginSubmitted()),
    skip: 3,
    expect: () => [
      isA<LoginState>().having((s) => s.status, 'status', FormStatus.submitting),
      isA<LoginState>()
          .having((s) => s.status, 'status', FormStatus.success)
          .having((s) => s.outcome?.value, 'outcome', const LoggedIn(testUser)),
    ],
  );

  blocTest<LoginBloc, LoginState>(
    'təsdiqlənməmiş hesab təsdiq mərhələsinə yönəldilir',
    build: () {
      repo.loginResult = const Ok(
        NeedsVerification(RegistrationTicket(email: 'eli@sirket.az', maskedPhone: '+994 (50) ***-**-67')),
      );
      return LoginBloc(repo);
    },
    act: (b) => b
      ..add(const LoginEmailChanged('eli@sirket.az'))
      ..add(const LoginPasswordChanged('secret1'))
      ..add(const LoginSubmitted()),
    verify: (b) => expect(b.state.outcome?.value, isA<NeedsVerification>()),
  );

  blocTest<LoginBloc, LoginState>(
    'server xətası bildiriş kimi ötürülür',
    build: () {
      repo.loginResult = const Err(Failure(FailureCode.invalidCredentials));
      return LoginBloc(repo);
    },
    act: (b) => b
      ..add(const LoginEmailChanged('wrong@tender.az'))
      ..add(const LoginPasswordChanged('secret1'))
      ..add(const LoginSubmitted()),
    skip: 4,
    expect: () => [
      isA<LoginState>()
          .having((s) => s.status, 'status', FormStatus.failure)
          .having((s) => s.failure?.value.code, 'failure', FailureCode.invalidCredentials),
    ],
  );
}
