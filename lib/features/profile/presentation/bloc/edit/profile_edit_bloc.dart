import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/bloc/notice.dart';
import '../../../../../core/bloc/status.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/result/result.dart';
import '../../../../../core/utils/field_error.dart';
import '../../../../../core/utils/validators.dart';
import '../../../../auth/domain/entities/user.dart';
import '../../../domain/entities/contact_code.dart';
import '../../../domain/repositories/profile_repository.dart';

part 'profile_edit_event.dart';
part 'profile_edit_state.dart';

/// Şirkət və əlaqə məlumatlarının redaktəsi. VÖEN dəyişdirilmir.
/// Yeni nömrə SMS kodu ilə, yeni e-poçt məktubla gələn kodla təsdiqlənir: əvvəl nömrə, sonra ünvan,
/// qalan məlumatlar ən sonda yazılır.
class ProfileEditBloc extends Bloc<ProfileEditEvent, ProfileEditState> {
  ProfileEditBloc(this._repository, User user) : super(ProfileEditState.of(user)) {
    on<ProfileEditFullNameChanged>((e, emit) => emit(state.copyWith(fullName: e.value)));
    on<ProfileEditCompanyChanged>((e, emit) => emit(state.copyWith(companyName: e.value)));
    on<ProfileEditPhoneChanged>((e, emit) => emit(state.copyWith(phone: e.value.replaceAll(RegExp(r'\D'), ''))));
    on<ProfileEditEmailChanged>((e, emit) => emit(state.copyWith(email: e.value)));
    on<ProfileEditSubmitted>(_onSubmitted, transformer: droppable());
    on<ProfileEditCodeConfirmed>(_onCodeConfirmed, transformer: droppable());
  }

  final ProfileRepository _repository;

  Future<void> _onSubmitted(ProfileEditSubmitted event, Emitter<ProfileEditState> emit) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;
    emit(state.copyWith(status: FormStatus.submitting));
    await _next(emit);
  }

  /// Kod düzgündür: server nömrəni və ya ünvanı artıq dəyişib.
  Future<void> _onCodeConfirmed(ProfileEditCodeConfirmed event, Emitter<ProfileEditState> emit) async {
    final sent = event.sent;
    emit(switch (sent.channel) {
      ContactChannel.phone => state.copyWith(
          phone: ProfileEditState.localDigits(sent.to),
          savedPhone: ProfileEditState.localDigits(sent.to),
          status: FormStatus.submitting,
        ),
      ContactChannel.email => state.copyWith(email: sent.to, savedEmail: sent.to, status: FormStatus.submitting),
    });
    await _next(emit);
  }

  /// Hələ təsdiqlənməmiş dəyişikliyin kodunu istəyir, belə dəyişiklik qalmayıbsa, formanı yazır.
  Future<void> _next(Emitter<ProfileEditState> emit) async {
    final (channel, to) = switch (state) {
      ProfileEditState(phoneChanged: true) => (ContactChannel.phone, '+994${state.phone}'),
      ProfileEditState(emailChanged: true) => (ContactChannel.email, state.typedEmail),
      _ => (null, ''),
    };
    if (channel == null) return _save(emit);
    final result = await _repository.requestCode(channel, to);
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: FormStatus.initial, codeSent: Notice(value)));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: Notice(failure)));
    }
  }

  Future<void> _save(Emitter<ProfileEditState> emit) async {
    final result = await _repository.update(
      fullName: state.fullName.trim(),
      companyName: state.companyName.trim(),
    );
    switch (result) {
      case Ok():
        emit(state.copyWith(status: FormStatus.success));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: Notice(failure)));
    }
  }
}
