import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/notifications/domain/entities/push_kind.dart';
import 'package:tender/features/notifications/domain/repositories/notification_repository.dart';
import 'package:tender/features/notifications/presentation/bloc/push_kinds/push_kinds_bloc.dart';

const _tender = PushKind(kind: 'tender', title: 'Yeni uyğun tenderlər', on: true);
const _ending = PushKind(kind: 'plan_end', title: 'Paketin bitməsi', on: true);

class _Repository implements NotificationRepository {
  Result<List<PushKind>> kinds = const Ok([_tender, _ending]);
  Result<List<PushKind>>? saved;
  final changes = <(String, bool)>[];

  @override
  Future<Result<List<PushKind>>> getKinds() async => kinds;

  @override
  Future<Result<List<PushKind>>> setKind(String kind, {required bool on}) async {
    changes.add((kind, on));
    return saved ?? Ok([for (final k in [_tender, _ending]) k.kind == kind ? k.copyWith(on: on) : k]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  late _Repository repository;
  late PushKindsBloc bloc;

  setUp(() {
    repository = _Repository();
    bloc = PushKindsBloc(repository);
  });
  tearDown(() => bloc.close());

  test('növlər yüklənir, biri bağlanır', () async {
    bloc.add(const PushKindsStarted());
    await _settle();
    expect(bloc.state.status, LoadStatus.success);
    expect(bloc.state.kinds, [_tender, _ending]);

    bloc.add(const PushKindToggled('plan_end', on: false));
    await _settle();
    expect(repository.changes, [('plan_end', false)]);
    expect(bloc.state.kinds, [_tender, _ending.copyWith(on: false)]);
    expect(bloc.state.saveFailure, isNull);
  });

  test('saxlanmadısa, seçim geri qayıdır və xəbər verilir', () async {
    bloc.add(const PushKindsStarted());
    await _settle();
    repository.saved = const Err(Failure(FailureCode.network));
    bloc.add(const PushKindToggled('tender', on: false));
    await _settle();
    expect(bloc.state.kinds, [_tender, _ending]);
    expect(bloc.state.saveFailure?.value, const Failure(FailureCode.network));
  });

  test('server push-ları açmayıbsa (404), "tezliklə"', () async {
    repository.kinds = const Err(Failure(FailureCode.notFound));
    bloc.add(const PushKindsStarted());
    await _settle();
    expect(bloc.state.unavailable, isTrue);
  });
}
