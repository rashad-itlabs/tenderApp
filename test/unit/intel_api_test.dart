import 'package:flutter_test/flutter_test.dart';
import 'package:tender/features/intel/data/models/intel_json.dart';
import 'package:tender/features/intel/data/models/intel_query.dart';
import 'package:tender/features/intel/domain/entities/company.dart';
import 'package:tender/features/intel/domain/entities/intel.dart';
import 'package:tender/features/intel/domain/entities/past_tender.dart';
import 'package:tender/features/tenders/domain/entities/tender.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';

void main() {
  group('IntelQuery', () {
    test('boş filtr', () {
      expect(IntelQuery.pastTenders(const PastTenderFilter(), 1), {'status': 'completed', 'sort': 'newest', 'page': '1'});
      expect(
        IntelQuery.competitors(const CompanyFilter(sort: CompetitorSort.total), 1),
        {'period': 'all', 'page': '1', 'sort': 'total'},
      );
    });

    test('bütün filtrlər', () {
      final q = IntelQuery.pastTenders(
        PastTenderFilter(
          cancelled: true,
          query: 'nasos',
          buyer: 'idarə',
          buyerKey: 'AB & C',
          category: CategoryCode.construction,
          type: ProcurementType.open,
          minPrice: 1000,
          from: DateTime(2026, 2, 3),
          to: DateTime(2026, 11, 30),
          sort: PastTenderSort.priceDesc,
        ),
        3,
      );
      expect(q, {
        'status': 'cancelled',
        'q': 'nasos',
        'buyer': 'idarə',
        'buyer_key': 'AB & C',
        'category': 'Tikinti və Təmir',
        'event_type': '7',
        'min_price': '1000.0',
        'date_from': '2026-02-03',
        'date_to': '2026-11-30',
        'sort': 'price_desc',
        'page': '3',
      });
      expect(
        IntelQuery.buyers(
          const CompanyFilter(sort: BuyerSort.rate, query: '14000', minimum: 5, period: IntelPeriod.quarter),
          2,
        ),
        {'q': '14000', 'period': '90', 'page': '2', 'min_count': '5', 'sort': 'rate'},
      );
    });
  });

  group('PastTenderFilter', () {
    test('ləğv edilənlərdə qalib və qənaət şərtləri götürülür', () {
      final f = const PastTenderFilter(winner: 'mmc', buyer: 'idarə', sort: PastTenderSort.savings)
          .withCancelled(cancelled: true);
      expect((f.cancelled, f.winner, f.buyer, f.sort), (true, '', 'idarə', PastTenderSort.newest));
    });

    test('şirkət şərti tək götürülür', () {
      final f = const PastTenderFilter(winnerKey: 'A', companyName: 'A MMC', category: CategoryCode.it).withoutCompany();
      expect((f.winnerKey, f.companyName, f.category), (null, null, CategoryCode.it));
    });
  });

  group('IntelJson', () {
    test('keçmiş tenderlər', () {
      final page = IntelJson.pastTenders(const {
        'ok': true,
        'paid': true,
        'free_days': 30,
        'items': [
          {
            'event_id': 9048,
            'event_type': 1,
            'event_status': 2,
            'event_name': 'Satınalma 48',
            'buyer_name': 'Nümunə Şəhər İdarəsi',
            'buyer_key': 'NÜMUNƏ ŞƏHƏR IDARƏSI',
            'winner_name': 'Örnək Tibb MMC',
            'winner_key': 'ÖRNƏK TIBB',
            'winner_price': 90.0,
            'estimated_amount': 100.0,
            'category': 'Xidmətlər və Konsaltinq',
            'diff_pct': -10.0,
            'etender_url': 'https://www.etender.gov.az/main/competition/detail/9048',
            'date': '2026-12-12 18:35:17',
            'reason': '',
          },
          {'event_id': 9135, 'event_type': 4, 'event_status': 3, 'estimated_amount': 0, 'reason': 'İştirakçı olmayıb'},
        ],
        'total_items': 266,
        'total_pages': 11,
        'page': 1,
        'stats': {'total': 900.5, 'average': 90, 'avg_diff': -11.1, 'saved': 74},
      });
      expect((page.total, page.pages, page.hasMore, page.access.paid), (266, 11, true, true));
      expect(page.totals, const IntelTotals(amount: 900.5, average: 90, saved: 74, diffPct: -11.1));

      final [won, cancelled] = page.items;
      expect((won.cancelled, won.type, won.category), (false, ProcurementType.open, CategoryCode.services));
      expect((won.price, won.estimate, won.diffPct), (90, 100, -10));
      expect((won.winnerKey, won.cancelReason), ('ÖRNƏK TIBB', null));
      expect((cancelled.cancelled, cancelled.type, cancelled.estimate), (true, ProcurementType.quotation, null));
      expect(cancelled.cancelReason, 'İştirakçı olmayıb');
    });

    test('şirkət profili: serverin müsbət "qənaəti" tətbiqdə mənfi fərqdir', () {
      final p = IntelJson.competitorProfile(const {
        'paid': false,
        'free_days': 30,
        'profile': {
          'key': 'SINAQ TIKINTI',
          'name': 'Sınaq Tikinti MMC',
          'wins': 50,
          'savings': 9.6,
          'savings_n': 44,
          'top_buyers': [
            {'key': 'NÜMUNƏ', 'wins': 21, 'total': 500.0, 'name': 'Nümunə İdarəsi'},
          ],
          'categories': [
            {'label': 'Energetika və Kommunal', 'count': 8, 'total': 260.0},
          ],
          'monthly': [
            {'ym': '2025-01', 'count': 2, 'value': 10.5},
          ],
          'recent': [
            {
              'event_id': 9025,
              'event_name': 'Satınalma 25',
              'event_type': 'Açıq tender',
              'buyer_name': 'Nümunə & Şəhər',
              'buyer_url': '/buyers/profile?key=N%C3%9CMUN%C6%8F+%26+%C5%9E%C6%8FH%C6%8FR',
              'price': 9368.16,
              'savings': -3.5,
            },
          ],
        },
      });
      expect((p.access, p.diffPct, p.diffCount), (const IntelAccess(paid: false, freeDays: 30), -9.6, 44));
      expect((p.buyers.single.label, p.buyers.single.count), ('Nümunə İdarəsi', 21));
      expect(p.categories.single.category, CategoryCode.energy);
      expect(p.monthly.single, TimePoint(start: DateTime(2025), count: 2, amount: 10.5));
      final recent = p.recent.single;
      expect((recent.buyerKey, recent.type, recent.diffPct), ('NÜMUNƏ & ŞƏHƏR', ProcurementType.open, 3.5));
    });

    test('təşkilat profili', () {
      final p = IntelJson.buyerProfile(const {
        'paid': true,
        'profile': {
          'key': 'ÖRNƏK KLINIKA',
          'name': 'Örnək Klinika PHŞ',
          'voen': '',
          'voens': ['1400000003', '1400000004'],
          'open_count': 1,
          'open_tenders': [
            {'event_id': 5004, 'event_name': 'Nasos', 'end_date': '2026-12-17 21:35:17', 'budget': 0},
          ],
          'completed': 0,
          'cancelled': 0,
        },
      });
      expect(p.voens, ['1400000003', '1400000004']);
      expect((p.openTenders.single.id, p.openTenders.single.budget), ('5004', null));
      expect(p.hasResults, isFalse);
    });

    test('bazar analitikası', () {
      const json = {
        'paid': true,
        'free_days': 30,
        'kpi': {'count': 266, 'total': 645.0, 'savings_pct': -11.1, 'n_est': 242, 'cancelled': 34, 'cancel_share': 11.3},
        'timeline': {
          'grain': 'week',
          'bars': [
            {'start': '2026-12-07', 'count': 5, 'total': 15.5, 'partial': true},
          ],
        },
        'season': {
          'years': [2024, 2025],
          'months': [
            {'month': 1, 'share': 4.5, 'avg_count': 4.0},
          ],
        },
        'categories': [
          {'name': 'Tikinti və Təmir', 'count': 27, 'total': 69.0, 'amount_share': 10.7, 'savings': -14.2},
          {'name': 'Təsnif olunmayıb', 'count': 1, 'total': 1.0},
        ],
        'prices': [
          {'label': '10 min AZN-dək', 'count': 58, 'count_share': 21.8, 'amount_share': .5},
        ],
        'winners': [
          {'key': 'A', 'name': 'A MMC', 'count': 50, 'total': 12.0, 'partners': 3},
        ],
      };
      final a = IntelJson.analytics(json);
      expect((a.count, a.diffPct, a.diffCount, a.cancelShare), (266, -11.1, 242, 11.3));
      expect(a.timeline.single, TimePoint(start: DateTime(2026, 12, 7), count: 5, amount: 15.5, partial: true));
      expect((a.season?.fromYear, a.season?.toYear, a.season?.months.single.share), (2024, 2025, 4.5));
      expect((a.categories.first.category, a.categories.first.diffPct), (CategoryCode.construction, -14.2));
      expect((a.categories.last.category, a.categories.last.label), (null, 'Təsnif olunmayıb'));
      expect((a.prices.single.share, a.prices.single.amountShare), (21.8, .5));
      expect((a.winners.single.key, a.winners.single.partners), ('A', 3));

      expect(IntelJson.analytics({...json, 'season': null}).season, isNull);
    });

    test('arxiv hazır deyilsə', () {
      final page = IntelJson.competitors(const {'ready': false, 'items': <Object>[], 'total': 0});
      expect((page.ready, page.items.length, page.hasMore), (false, 0, false));
    });
  });
}
