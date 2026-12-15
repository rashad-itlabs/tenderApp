import 'package:flutter_test/flutter_test.dart';
import 'package:tender/features/tenders/data/models/tender_model.dart';
import 'package:tender/features/tenders/data/models/tender_query.dart';
import 'package:tender/features/tenders/domain/entities/tender.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';
import 'package:tender/features/tenders/domain/entities/tender_filter.dart';

void main() {
  group('TenderQuery', () {
    test('boş filtr yalnız sıralama və səhifə göndərir', () {
      expect(TenderQuery.fromFilter(const TenderFilter(), page: 2, pageSize: 10), {
        'sort': 'newest',
        'page': '2',
        'page_size': '10',
      });
    });

    test('bütün filtrlər', () {
      final q = TenderQuery.fromFilter(const TenderFilter(
        query: ' nasos ',
        categories: {CategoryCode.construction, CategoryCode.it},
        period: PublishedPeriod.last30,
        status: DeadlineStatus.urgent,
        budgetMin: 1000,
        budgetMax: 5000,
        types: {ProcurementType.open, ProcurementType.quotation},
        sort: TenderSort.endingSoon,
      ));
      expect(q['search'], 'nasos');
      expect(q['category'], contains('Tikinti və Təmir'));
      expect(q['publish_period'], '30d');
      expect(q['status'], 'ending_soon');
      expect((q['min_budget'], q['max_budget']), ('1000', '5000'));
      expect(q['event_type'], '1,2,6,7,4');
      expect(q['sort'], 'deadline_asc');
    });

    test('sürətli chip və pəncərə filtri birlikdə: qısa müddət qalır', () {
      const f = TenderFilter(period: PublishedPeriod.last7, quick: QuickFilter.today);
      expect(TenderQuery.fromFilter(f)['publish_period'], 'today');
    });
  });

  group('TenderModel', () {
    test('siyahı sətri', () {
      final t = TenderModel.fromListJson(const {
        'event_id': 363101,
        'event_name': 'Əsaslı təmir',
        'buyer_organization': 'Agentlik',
        'category': 'Tikinti və Təmir',
        'event_type': 4,
        'publish_date': '2026-12-08 09:30',
        'end_date': '2026-12-28 17:00:00',
        'budget': 0,
        'detail_url': '/my-account',
      }).toEntity();
      expect(t.id, '363101');
      expect(t.category, CategoryCode.construction);
      expect(t.type, ProcurementType.quotation);
      // Bakı vaxtı UTC+4.
      expect(t.deadline?.toUtc(), DateTime.utc(2026, 12, 28, 13));
      expect(t.budget, isNull, reason: 'server büdcəsiz tenderi 0 ilə qaytarır');
      expect(t.sourceUrl, isNull, reason: 'nisbi ünvan brauzerdə açılmır');
    });

    test('çatışmayan sahələr tətbiqi dayandırmır', () {
      final t = TenderModel.fromListJson(const {'event_id': 'ext-1', 'sector': 'private'}).toEntity();
      expect((t.isPrivate, t.type, t.publishedAt, t.deadline), (true, null, null, null));
      expect(t.category, CategoryCode.other);
    });

    test('detal cavabı', () {
      final t = TenderModel.fromDetailJson(const {
        'ok': true,
        'event_id': 5001,
        'saved': {'remind': 1},
        'tender': {
          'event_name': 'Nasos',
          'etender_url': 'https://etender.gov.az/main/competition/detail/5001',
          'contact_persons': [
            {'fullName': 'Aysel Quliyeva', 'contact': 'aysel@example.test', 'phoneNumber': '0125551122'},
            {'fullName': null, 'contact': null},
          ],
          'bom_lines': [
            {'name': 'Nasos', 'description': 'Nasos', 'quantity': 3.0, 'unitOfMeasure': 'ədəd'},
          ],
          'bom_total_items': 7,
          'external': {
            'attachments': [
              {'name': 'Şərtlər', 'url': 'https://example.test/a.pdf'},
              {'name': 'Zərərli', 'url': 'javascript:alert(1)'},
            ],
          },
        },
      }).toEntity();
      expect(t.reminderOn, isTrue);
      expect(t.contacts, hasLength(1));
      expect((t.contacts.single.phone, t.contacts.single.email), ('0125551122', 'aysel@example.test'));
      expect((t.lots.single.quantity, t.lots.single.description, t.lotCount), ('3', null, 7));
      expect(t.documents.map((d) => d.name), ['Şərtlər']);
    });
  });
}
