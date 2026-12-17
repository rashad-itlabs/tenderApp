import 'package:flutter_test/flutter_test.dart';
import 'package:tender/features/market/data/models/market_json.dart';
import 'package:tender/features/market/data/models/market_query.dart';
import 'package:tender/features/market/domain/entities/contract.dart';
import 'package:tender/features/market/domain/entities/purchase_plan.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';

// Cavablar serverin öz testlərindəndir (tests/test_mobile_plans.py, tests/test_mobile_contracts.py).
void main() {
  group('MarketQuery.plans', () {
    test('boş filtr', () => expect(MarketQuery.plans(const PlanFilter(), 1), {'page': '1'}));

    test('bütün filtrlər', () {
      const filter = PlanFilter(
        query: 'kabel',
        year: 2027,
        month: 3,
        buyer: 'idarə',
        buyerKey: 'AB & C',
        category: CategoryCode.construction,
        method: PlanMethod.proposals,
        addedDays: 7,
        sort: PlanSort.newest,
      );
      expect(MarketQuery.plans(filter, 2), {
        'q': 'kabel',
        'year': '2027',
        'month': '3',
        'buyer': 'idarə',
        'buyer_key': 'AB & C',
        'category': 'Tikinti və Təmir',
        'type': '5',
        'added': '7',
        'sort': 'new',
        'page': '2',
      });
    });

    test('öz kateqoriyaları və hamıya açıq üsullar', () {
      expect(
        MarketQuery.plans(const PlanFilter(mine: true, openToAll: true, sort: PlanSort.buyer), 1),
        {'category': 'mine', 'type': 'open', 'sort': 'buyer', 'page': '1'},
      );
    });

    test('izlənənlərdə başqa şərt göndərilmir', () {
      expect(MarketQuery.plans(const PlanFilter(followed: true, query: 'kabel', year: 2027), 1), {'followed': '1'});
    });
  });

  group('MarketQuery.contracts', () {
    test('boş filtr', () => expect(MarketQuery.contracts(const ContractFilter(), 1), {'page': '1'}));

    test('bütün filtrlər', () {
      const filter = ContractFilter(
        query: 'nasos',
        buyer: 'idarə',
        supplier: 'mmc',
        buyerKey: 'B',
        supplierKey: 'S',
        category: CategoryCode.it,
        kind: ContractKind.other,
        minAmount: 1000,
        sort: ContractSort.amountDesc,
      );
      expect(MarketQuery.contracts(filter, 3), {
        'q': 'nasos',
        'buyer': 'idarə',
        'supplier': 'mmc',
        'buyer_key': 'B',
        'supplier_key': 'S',
        'category': 'İT və Proqram Təminatı',
        'kind': 'rest',
        'min_price': '1000',
        'sort': 'high',
        'page': '3',
      });
      expect(MarketQuery.contracts(const ContractFilter(withoutTender: true), 1), {'kind': 'without', 'page': '1'});
    });

    test('tezliklə bitənlər', () {
      const filter = ContractFilter(ending: true, reason: RenewalReason.repeats, sort: ContractSort.endsSoon);
      expect(MarketQuery.contracts(filter, 1), {'view': 'ending', 'why': 'repeats', 'sort': 'until', 'page': '1'});
      // "0" — məbləğə baxılmır, yoxluğu isə hesabda saxlanmış məbləğdir.
      expect(MarketQuery.contracts(const ContractFilter(ending: true, minAmount: 0), 1)['min_price'], '0');
    });
  });

  test('bölmə dəyişəndə axtarış və tərəflər qalır, o biri bölmənin şərtləri götürülür', () {
    const filter = ContractFilter(
      query: 'nasos',
      supplierKey: 'S',
      companyName: 'S MMC',
      category: CategoryCode.it,
      kind: ContractKind.direct,
      minAmount: 1000,
      sort: ContractSort.oldest,
    );
    expect(
      filter.withEnding(ending: true),
      const ContractFilter(
        ending: true,
        query: 'nasos',
        supplierKey: 'S',
        companyName: 'S MMC',
        category: CategoryCode.it,
      ),
    );
    expect((filter.withoutCompany().supplierKey, filter.withoutCompany().companyName), (null, null));
  });

  group('MarketJson.plans', () {
    Map<String, dynamic> line(Map<String, dynamic> fields) => {
          'id': 1,
          'year': 2027,
          'planned_month': '2027-01',
          'month_label': 'Yan 2027',
          'name': 'Kabel və elektrik avadanlığının alınması',
          'event_type': 7,
          'type_label': 'Açıq tender',
          'category': 'Energetika və Kommunal',
          'buyer_name': 'Nümunə Enerji ASC',
          'buyer_key': 'NÜMUNƏ ENERJI',
          'state': 'new',
          'state_label': 'Dünən əlavə olunub',
          'added_at': '2026-12-15 18:00:00',
          'event_id': null,
          'outside': false,
          'followed': false,
          'amount': null,
          'amount_label': '',
          'etender_url': '',
          'buyer_profile': false,
          'can_follow': true,
          ...fields,
        };

    Map<String, dynamic> answer(Map<String, dynamic> fields) => {
          'ok': true,
          'ready': true,
          'paid': true,
          'free_lines': 5,
          'year': 2027,
          'years': [
            {'year': 2027, 'count': 6},
          ],
          'filters': {'year': 2027, 'month': 0, 'buyer_name': ''},
          'followed': false,
          'has_mine': false,
          'follow_count': 2,
          'follow_limit': 500,
          'alerts': false,
          'history': true,
          'begun': false,
          'months': [
            {'month': 1, 'label': 'Yan', 'name': 'Yanvar', 'count': 2, 'over': false},
            {'month': 12, 'label': 'Dek', 'name': 'Dekabr', 'count': 1, 'over': true},
          ],
          'tiles': [
            {'days': null, 'key': 'open', 'count': 5, 'label': 'hamıya açıq üsulla', 'on': true, 'change': {'type': ''}},
            {'days': 7, 'key': 'added', 'count': 0, 'label': 'son 7 gündə əlavə olunub', 'on': false, 'change': null},
            {'days': null, 'key': 'sonra-əlavə-olunan', 'count': 2, 'label': '?', 'on': false, 'change': null},
            {'days': null, 'key': 'buyers', 'count': 2, 'label': 'təşkilat', 'on': false, 'change': null},
          ],
          'total': 6,
          'page': 1,
          'pages': 1,
          'items': <Map<String, dynamic>>[],
          ...fields,
        };

    test('səhifə', () {
      final page = MarketJson.plans(answer({'items': [line({})]}));
      expect((page.ready, page.access.paid, page.followed, page.begun), (true, true, false, false));
      expect((page.year, page.years.single.count, page.followCount, page.hasHistory, page.alerts), (2027, 6, 2, true, false));
      expect(page.buyerName, isNull);
      expect(page.months, [(month: 1, count: 2, over: false), (month: 12, count: 1, over: true)]);
      // Tətbiqin tanımadığı rəqəm buraxılır.
      expect(page.tiles.map((t) => t.kind), [PlanTileKind.openToAll, PlanTileKind.added, PlanTileKind.buyers]);
      expect((page.tiles[0].selected, page.tiles[0].enabled), (true, true));
      expect((page.tiles[1].days, page.tiles[1].enabled), (7, false));

      final one = page.items.single;
      expect((one.id, one.state, one.method, one.category), (1, PlanState.added, PlanMethod.open, CategoryCode.energy));
      expect((one.month, one.addedAt), (DateTime(2027), DateTime(2026, 12, 15)));
      expect((one.amount, one.tenderId, one.externalUrl), (null, null, null));
      expect((one.buyerKey, one.buyerHasProfile, one.canFollow, one.followed), ('NÜMUNƏ ENERJI', false, true, false));
    });

    test('tenderi elan olunub: bizdə və yalnız etender-də', () {
      const url = 'https://www.etender.gov.az/main/competition/detail/701';
      final [ours, outside, priced] = MarketJson.plans(answer({
        'items': [
          line({'state': 'announced', 'event_id': 700, 'can_follow': false}),
          line({'state': 'announced', 'event_id': 701, 'outside': true, 'etender_url': url, 'can_follow': false}),
          line({'state': 'late', 'amount': 25000.5, 'event_type': 99}),
        ],
      })).items;
      expect((ours.state, ours.tenderId, ours.externalUrl), (PlanState.announced, '700', null));
      expect((outside.tenderId, outside.externalUrl), (null, url));
      expect((priced.state, priced.amount, priced.method), (PlanState.late, 25000.5, null));
    });

    test('hələ yüklənməyib və paketsiz hesab', () {
      final page = MarketJson.plans(answer({'ready': false, 'paid': false, 'filters': null, 'years': <dynamic>[], 'total': 0}));
      expect((page.ready, page.access.paid, page.years.length, page.items.length), (false, false, 0, 0));
    });
  });

  group('MarketJson.history', () {
    test('əvvəlki alışlar', () {
      final history = MarketJson.history(const {
        'ok': true,
        'paid': true,
        'count': 4,
        'first_year': 2024,
        'same': true,
        'price_min': 13282.0,
        'price_max': 15213.0,
        'leader': {'name': '"NÜMUNƏ SERVİS" MMC', 'key': 'NÜMUNƏ SERVIS', 'won': 3},
        'tenders': 6,
        'buyer_key': 'NÜMUNƏ DÖVLƏT AGENTLIYI',
        'items': [
          {
            'date': '2026-01-21',
            'name': 'Liftlərə texniki xidmətin satın alınması',
            'event_id': 1,
            'winner': '"NÜMUNƏ SERVİS" MMC',
            'winner_known': true,
            'price': 15187.0,
            'currency': 'AZN',
            'estimate': 16500.0,
            'diff_pct': -7.957575757575758,
            'winner_key': 'NÜMUNƏ SERVIS',
            'contract': false,
            'outside': true,
            'etender_url': 'https://www.etender.gov.az/main/competition/detail/1',
          },
        ],
      });
      expect((history.paid, history.same, history.count, history.firstYear), (true, true, 4, 2024));
      expect((history.minPrice, history.maxPrice, history.leader), (13282, 15213, (name: '"NÜMUNƏ SERVİS" MMC', won: 3)));
      expect((history.tenderCount, history.buyerKey), (6, 'NÜMUNƏ DÖVLƏT AGENTLIYI'));
      final row = history.purchases.single;
      expect((row.date, row.price, row.fromContract, row.winnerHasProfile), (DateTime(2026, 1, 21), 15187, false, true));
      expect((row.tenderId, row.externalUrl), (null, 'https://www.etender.gov.az/main/competition/detail/1'));
      expect(row.diffPct, closeTo(-7.96, .01));
    });

    test('paketsiz hesab yalnız sayı görür', () {
      final history = MarketJson.history(const {
        'ok': true,
        'paid': false,
        'count': 4,
        'first_year': 2024,
        'same': true,
        'price_min': null,
        'price_max': null,
        'leader': null,
        'tenders': 0,
        'buyer_key': '',
        'items': <dynamic>[],
      });
      expect((history.paid, history.count, history.firstYear), (false, 4, 2024));
      expect((history.leader, history.minPrice, history.buyerKey, history.purchases.length), (null, null, null, 0));
    });
  });

  group('MarketJson.contracts', () {
    Map<String, dynamic> contract(Map<String, dynamic> fields) => {
          'id': 1,
          'name': 'Kabel alınması',
          'kind': 'tender',
          'kind_label': 'Açıq tender',
          'without_tender': false,
          'amount': 12000.0,
          'currency': 'AZN',
          'amount_label': '12,000 ₼',
          'contract_date': '2026-12-13',
          'publish_date': '2026-12-15 10:00:00',
          'expire_date': '2027-01-15',
          'days_left': 30,
          'category': 'Energetika və Kommunal',
          'buyer_name': 'Nümunə Rayon Təhsil Şöbəsi',
          'buyer_key': 'NÜMUNƏ RAYON TƏHSIL ŞÖBƏSI',
          'supplier_name': '"Alfa" MMC',
          'supplier_key': 'ALFA',
          'event_id': null,
          'outside': true,
          'etender_url': '',
          'buyer_profile': false,
          'supplier_profile': true,
          'why': null,
          ...fields,
        };

    Map<String, dynamic> answer(Map<String, dynamic> fields) => {
          'ok': true,
          'ready': true,
          'paid': true,
          'full': true,
          'free_days': 30,
          'view': '',
          'ending_days': 60,
          'judged': true,
          'min_amount': 5000,
          'letter': null,
          'filters': <String, dynamic>{},
          'has_mine': true,
          'corrected': <String, dynamic>{},
          'kinds': <dynamic>[],
          'whys': <dynamic>[],
          'total': 1,
          'sum': null,
          'without': null,
          'page': 1,
          'pages': 1,
          'items': <dynamic>[],
          ...fields,
        };

    test('bütün müqavilələr', () {
      final page = MarketJson.contracts(answer({
        'sum': 60000.0,
        'without': 2,
        'kinds': [
          {'key': '', 'label': 'Hamısı', 'count': 7},
          {'key': 'tender', 'label': 'Açıq tender', 'count': 3},
          {'key': 'direct', 'label': 'Birbaşa müqavilə', 'count': 1},
          {'key': 'rest', 'label': 'Digər', 'count': 2},
        ],
        'corrected': {'q': 'kabel'},
        'items': [
          contract({}),
          contract({'kind': 'direct', 'without_tender': true, 'name': '', 'amount': null, 'event_id': 5, 'outside': false}),
        ],
      }));
      expect((page.ending, page.full, page.judged, page.letter, page.hasMine), (false, true, true, null, true));
      expect((page.sum, page.withoutTender, page.corrected), (60000, 2, 'kabel'));
      expect(page.kinds, {ContractKind.tender: 3, ContractKind.direct: 1, ContractKind.other: 2});

      final [first, second] = page.items;
      expect((first.signedOn, first.endsOn, first.daysLeft), (DateTime(2026, 12, 13), DateTime(2027, 1, 15), 30));
      expect((first.tenderId, first.externalUrl, first.renewal), (null, null, null));
      expect((first.buyerHasProfile, first.supplierHasProfile), (false, true));
      expect((second.kind, second.withoutTender, second.title, second.amount), (ContractKind.direct, true, null, null));
      expect(second.tenderId, '5');
    });

    test('tezliklə bitənlər: niyə yenə alınacaq', () {
      Map<String, dynamic> why(String key, Map<String, dynamic> fields) => {
            'key': key,
            'label': key,
            'text': '',
            'tender_id': null,
            'deadline': null,
            'years': <dynamic>[],
            'every': null,
            'plan': null,
            ...fields,
          };
      final page = MarketJson.contracts(answer({
        'view': 'ending',
        'letter': false,
        'whys': [
          {'key': '', 'label': 'Hamısı', 'count': 3},
          {'key': 'announced', 'label': 'Artıq elan olunub', 'count': 1},
          {'key': 'once', 'label': 'Birdəfəlik', 'count': 4},
        ],
        'items': [
          contract({
            'expected': '2026-12',
            'why': why('announced', {'tender_id': 900, 'deadline': '2026-12-28 18:00:00'}),
          }),
          contract({
            'expected': '2027-02',
            'why': why('planned', {
              'plan': {'year': 2027, 'month': 2, 'buyer_key': 'B'},
            }),
          }),
          contract({
            'expected': '2027-03',
            'why': why('repeats', {
              'years': [2024, 2025, 2026],
              'every': 12,
            }),
          }),
          contract({'expected': null, 'why': why('yeni-əlamət', {})}),
        ],
      }));
      expect((page.ending, page.letter, page.endingDays, page.minAmount, page.corrected), (true, false, 60, 5000, null));
      expect(page.reasons, {RenewalReason.announced: 1, RenewalReason.once: 4});

      final [announced, planned, repeats, unknown] = page.items.map((c) => c.renewal).toList();
      expect((announced!.reason, announced.tenderId), (RenewalReason.announced, '900'));
      // etender vaxtı Bakı vaxtıdır.
      expect(announced.deadline!.toUtc(), DateTime.utc(2026, 12, 28, 14));
      expect((planned!.expected, planned.plan), (DateTime(2027, 2), const PlanFilter(year: 2027, month: 2, buyerKey: 'B')));
      expect(repeats!.years, [2024, 2025, 2026]);
      expect(repeats.everyMonths, 12);
      expect(unknown, isNull);
    });

    test('paketsiz hesab və hələ hazırlanan siyahı', () {
      final free = MarketJson.contracts(answer({'view': 'ending', 'paid': false, 'full': false, 'filters': null, 'sum': 36000.0}));
      expect((free.ending, free.full, free.access.paid, free.letter), (true, false, false, null));
      expect(MarketJson.contracts(answer({'view': 'ending', 'judged': false, 'total': 0})).judged, isFalse);
    });
  });
}
