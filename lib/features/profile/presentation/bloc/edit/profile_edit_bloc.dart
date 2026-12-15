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
import '../../../domain/repositories/profile_repository.dart';

part 'profile_edit_event.dart';
part 'profile_edit_state.dart';

/// Şirkət və əlaqə məlumatlarının redaktəsi. VÖEN və e-poçt dəyişdirilmir.
class ProfileEditBloc extends Bloc<ProfileEditEvent, ProfileEditState> {
  ProfileEditBloc(this._repository, User user) : super(ProfileEditState.of(user)) {
    on<ProfileEditFullNameChanged>((e, emit) => emit(state.copyWith(fullName: e.value)));
    on<ProfileEditCompanyChanged>((e, emit) => emit(state.copyWith(companyName: e.value)));
    on<ProfileEditPhoneChanged>((e, emit) => emit(state.copyWith(phone: e.value.replaceAll(RegExp(r'\D'), ''))));
    on<ProfileEditSubmitted>(_onSubmitted, transformer: droppable());
  }

  final ProfileRepository _repository;

  Future<void> _onSubmitted(ProfileEditSubmitted event, Emitter<ProfileEditState> emit) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;
    emit(state.copyWith(status: FormStatus.submitting));
    final result = await _repository.update(
      fullName: state.fullName.trim(),
      companyName: state.companyName.trim(),
      phone: '+994${state.phone}',
    );
    switch (result) {
      case Ok():
        emit(state.copyWith(status: FormStatus.success));
      case Err(:final failure):
        emit(state.copyWith(status: FormStatus.failure, failure: Notice(failure)));
    }
  }
}
