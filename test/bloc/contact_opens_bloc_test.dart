import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/contacts/domain/entities/contacts_directory.dart';
import 'package:tender/features/contacts/domain/repositories/contacts_repository.dart';
import 'package:tender/features/contacts/presentation/bloc/opens/contact_opens_bloc.dart';
import 'package:tender/features/tenders/domain/entities/tender_contacts.dart';

const _school = OrganisationRow(key: 'MƏKTƏB', name: 'Məktəb', people: 2, tenders: 5);
const _teacher = PersonRow(id: 7, organisationKey: 'MƏKTƏB', organisation: 'Məktəb', tenders: 1);
const _town = OrganisationRow(key: 'RAYON', name: 'Rayon', people: 1, tenders: 2);

class _Repository implements ContactsRepository {
  final pending = <ContactRow, Completer<Result<ContactsAnswer>>>{};

  @override
  Future<Result<ContactsAnswer>> open(ContactRow row) => (pending[row] = Completer()).future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

Ok<ContactsAnswer> _people(String name, int used) => Ok(ContactsOpened([TenderContact(name: name)], used: used));

void main() {
  late _Repository repository;
  late ContactOpensBloc bloc;

  setUp(() {
    repository = _Repository();
    bloc = ContactOpensBloc(repository)..add(const ContactOpensCounted(3));
  });
  tearDown(() => bloc.close());

  test('açılan təşkilatın şəxsləri də açılmış sayılır, say serverdən gəlir', () async {
    bloc.add(const ContactOpenRequested(_school));
    await _settle();
    expect((bloc.state.row, bloc.state.result, bloc.state.used), (_school, null, 3));
    expect(bloc.state.isOpened(_school), isFalse);

    final answer = _people('Aygün', 4);
    repository.pending[_school]!.complete(answer);
    await _settle();
    expect((bloc.state.result, bloc.state.used), (answer, 4));
    expect([_school, _teacher, _town].map(bloc.state.isOpened), [true, true, false]);
  });

  test('imtina və xəta heç nəyi açılmış saymır', () async {
    for (final Result<ContactsAnswer> answer in [
      const Ok(ContactsRefused(ContactsRefusal(message: 'Bu gün 50 təşkilat açmısınız'))),
      const Err(Failure(FailureCode.network)),
    ]) {
      bloc.add(const ContactOpenRequested(_school));
      await _settle();
      repository.pending[_school]!.complete(answer);
      await _settle();
      expect((bloc.state.result, bloc.state.used), (answer, 3));
      expect(bloc.state.opened, isEmpty);
    }
  });

  test('gecikmiş cavab başqa pəncərəyə düşmür, amma sayılır', () async {
    bloc.add(const ContactOpenRequested(_school));
    await _settle();
    bloc.add(const ContactOpenRequested(_town));
    await _settle();
    repository.pending[_school]!.complete(_people('Aygün', 4));
    await _settle();
    expect((bloc.state.row, bloc.state.result, bloc.state.used), (_town, null, 4));
    expect(bloc.state.isOpened(_school), isTrue);

    final answer = _people('Elçin', 5);
    repository.pending[_town]!.complete(answer);
    await _settle();
    expect((bloc.state.result, bloc.state.used), (answer, 5));
  });
}
