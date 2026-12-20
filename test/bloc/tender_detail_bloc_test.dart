import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/tenders/domain/entities/tender.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';
import 'package:tender/features/tenders/domain/repositories/tender_repository.dart';
import 'package:tender/features/tenders/presentation/bloc/tender_detail/tender_detail_bloc.dart';

const _people = ContactsOpened([TenderContact(name: 'Aygün Əliyeva', phone: '+994125550101')]);

class _Repository implements TenderRepository {
  Result<ContactsAnswer> answer = const Ok(_people);
  final opened = <String>[];

  @override
  Future<Result<Tender>> getTender(String id) async => const Ok(Tender(
        // Köhnə nömrə ilə açılan tenderin cavabında əsl nömrə gəlir.
        id: '5001',
        title: 'Nasos',
        organization: 'Məktəb',
        category: CategoryCode.other,
        hiddenContacts: HiddenContacts(people: 1, left: 50),
      ));

  @override
  Future<Result<ContactsAnswer>> openContacts(String id) async {
    opened.add(id);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle([int ms = 15]) => Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  late _Repository repository;
  late TenderDetailBloc bloc;

  setUp(() async {
    repository = _Repository();
    bloc = TenderDetailBloc(repository, '4001')..add(const TenderDetailStarted());
    await _settle();
  });

  tearDown(() => bloc.close());

  test('əlaqələr yalnız düymədən sonra və bir dəfə soruşulur', () async {
    expect(repository.opened, isEmpty);
    bloc
      ..add(const TenderDetailContactsRequested())
      ..add(const TenderDetailContactsRequested());
    await _settle(1);
    expect(bloc.state.contactsStatus, FormStatus.submitting);
    await _settle();
    expect(bloc.state.contacts, _people);
    bloc.add(const TenderDetailContactsRequested());
    await _settle();
    expect(repository.opened, ['5001']);
  });

  test('şəbəkə xətasından sonra yenidən cəhd etmək olur', () async {
    repository.answer = const Err(Failure(FailureCode.network));
    bloc.add(const TenderDetailContactsRequested());
    await _settle();
    expect((bloc.state.contacts, bloc.state.contactsStatus), (null, FormStatus.failure));
    expect(bloc.state.actionFailure?.value.code, FailureCode.network);

    repository.answer = const Ok(_people);
    bloc.add(const TenderDetailContactsRequested());
    await _settle();
    expect(bloc.state.contacts, _people);
  });
}
