import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/result/result.dart';
import '../../../../tenders/domain/entities/tender_contacts.dart';
import '../../../domain/entities/contacts_directory.dart';
import '../../../domain/repositories/contacts_repository.dart';

part 'contact_opens_event.dart';
part 'contact_opens_state.dart';

/// Əlaqələrin açılması: pəncərədə göstərilən cavab, açılmış sətirlər və günlük say.
class ContactOpensBloc extends Bloc<ContactOpensEvent, ContactOpensState> {
  ContactOpensBloc(this._repository) : super(const ContactOpensState()) {
    on<ContactOpensCounted>((e, emit) => emit(state.copyWith(used: e.used)));
    on<ContactOpenRequested>(_onRequested);
  }

  final ContactsRepository _repository;

  Future<void> _onRequested(ContactOpenRequested event, Emitter<ContactOpensState> emit) async {
    final row = event.row;
    emit(state.waitingFor(row));
    final result = await _repository.open(row);
    // Pəncərə bağlanıb başqası açılsa da, server bunu artıq sayıb.
    final next = switch (result) {
      Ok(value: ContactsOpened(:final used)) => state.copyWith(opened: {...state.opened, row.openKey}, used: used),
      _ => state,
    };
    emit(state.row == row ? next.copyWith(result: result) : next);
  }
}
