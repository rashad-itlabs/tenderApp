import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/errors/failure.dart';
import 'package:tender/core/result/result.dart';
import 'package:tender/features/market/domain/entities/purchase_plan.dart';
import 'package:tender/features/market/domain/repositories/market_repository.dart';
import 'package:tender/features/market/presentation/bloc/contract_prefs/contract_prefs_bloc.dart';
import 'package:tender/features/market/presentation/bloc/plan_follows/plan_follows_bloc.dart';

const _offline = Failure(FailureCode.network);

Future<void> _settle([Duration time = const Duration(milliseconds: 10)]) => Future<void>.delayed(time);

class _Repository implements MarketRepository {
  Result<void> answer = const Ok(null);
  final calls = <Object>[];

  Future<Result<void>> _reply(Object call) async {
    calls.add(call);
    await _settle(const Duration(milliseconds: 5));
    return answer;
  }

  @override
  Future<Result<void>> setPlanFollowed(int planId, {required bool followed}) => _reply((planId, followed));

  @override
  Future<Result<void>> saveMinAmount(int amount) => _reply(amount);

  @override
  Future<Result<void>> setLetter({required bool enabled}) => _reply(enabled);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Repository repository;
  setUp(() => repository = _Repository());

  group('PlanFollowsBloc', () {
    const fresh = PlanLine(id: 1, title: 'A', state: PlanState.planned, canFollow: true);
    const followed = PlanLine(id: 2, title: 'B', state: PlanState.planned, followed: true, canFollow: true);
    late PlanFollowsBloc bloc;

    setUp(() => bloc = PlanFollowsBloc(repository)..add(const PlanFollowsCounted(1)));
    tearDown(() => bloc.close());

    test('izləmə dərhal görünür, say da dəyişir', () async {
      bloc.add(const PlanFollowToggled(fresh));
      await _settle(Duration.zero);
      expect((bloc.state.isFollowed(fresh), bloc.state.isFollowed(followed), bloc.state.count), (true, true, 2));
      await _settle();
      expect(bloc.state.change?.value, (followed: true, failure: null));

      bloc.add(const PlanFollowToggled(followed));
      await _settle();
      expect((bloc.state.isFollowed(followed), bloc.state.count), (false, 1));
      expect(repository.calls, [(1, true), (2, false)]);
    });

    test('server qəbul etməsə, geri qaytarılır', () async {
      repository.answer = const Err(_offline);
      bloc.add(const PlanFollowToggled(fresh));
      await _settle();
      expect((bloc.state.isFollowed(fresh), bloc.state.count), (false, 1));
      expect(bloc.state.change?.value, (followed: false, failure: _offline));
    });

    test('ard-arda iki toxunuş sıra ilə gedir', () async {
      bloc
        ..add(const PlanFollowToggled(fresh))
        ..add(const PlanFollowToggled(fresh));
      await _settle(const Duration(milliseconds: 30));
      expect(repository.calls, [(1, true), (1, false)]);
      expect((bloc.state.isFollowed(fresh), bloc.state.count), (false, 1));
    });
  });

  group('ContractPrefsBloc', () {
    late ContractPrefsBloc bloc;

    setUp(() => bloc = ContractPrefsBloc(repository));
    tearDown(() => bloc.close());

    test('məktub dərhal açılır', () async {
      expect(bloc.state.letter, isNull);
      bloc.add(const ContractLetterToggled(enabled: true));
      await _settle(Duration.zero);
      expect((bloc.state.letter, bloc.state.outcome), (true, null));
      await _settle();
      expect(bloc.state.outcome?.value, (change: ContractPrefsChange.letterOn, failure: null));
    });

    test('server qəbul etməsə, məktub əvvəlki vəziyyətə qayıdır', () async {
      repository.answer = const Err(_offline);
      bloc.add(const ContractLetterToggled(enabled: true));
      await _settle();
      expect((bloc.state.letter, bloc.state.outcome?.value.failure), (false, _offline));
    });

    test('ən az məbləğ saxlanır', () async {
      bloc.add(const ContractMinAmountSaved(10000));
      await _settle();
      expect(repository.calls, [10000]);
      expect((bloc.state.letter, bloc.state.outcome?.value), (null, (change: ContractPrefsChange.minAmount, failure: null)));
    });
  });
}
