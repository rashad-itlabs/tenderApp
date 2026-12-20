import 'dart:math';

import '../../../domain/entities/tender.dart';
import '../../../domain/entities/tender_category.dart';
import '../../models/tender_model.dart';

/// Mock verilənlər bazası. Tarixlər tətbiqin işə düşdüyü ana görə hesablanır,
/// ona görə geri sayım və "təcili" statusları həmişə real görünür.
abstract final class TenderMockData {
  static final DateTime anchor = DateTime.now();

  static final List<TenderModel> all = _generate();

  /// Hər tenderdə eyni şəxslər; detalda yoxdur, `openContacts` qaytarır.
  static const contacts = [
    TenderContact(
      name: 'Aytən Quliyeva',
      position: 'Satınalma üzrə mütəxəssis',
      phone: '+994125550101',
      phoneLabel: '+994 12 555 01 01',
      phoneExt: '105',
      email: 'ayten@example.test',
    ),
    TenderContact(name: 'Elçin Məmmədov', position: 'Şöbə müdiri', phoneNote: '555-01-0X'),
  ];

  static TenderModel? byId(String id) {
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  static const _orgs = [
    'Dövlət Satınalmaları Agentliyi',
    'Rəqəmsal İnkişaf Mərkəzi',
    'Mərkəzi Klinika PHŞ',
    'Regional Təhsil İdarəsi',
    'Nəqliyyat Xidmətləri İdarəsi',
    'Enerji Təchizatı ASC',
    'Sumqayıt Şəhər İcra Hakimiyyəti',
    'Şəhər Metropoliteni QSC',
    'Regional Su Təchizatı İdarəsi',
    'Gəncə Şəhər Mərkəzi Xəstəxanası',
    'Kənd Təsərrüfatı Xidmətləri Mərkəzi',
    'Mədəniyyət Mərkəzləri İdarəsi',
    'Yol Təsərrüfatı İdarəsi',
    'İdman və Gənclər Mərkəzi',
  ];

  static const _locations = ['Bakı şəhəri', 'Sumqayıt şəhəri', 'Gəncə şəhəri', 'Lənkəran rayonu', 'Şəki şəhəri', 'Quba rayonu'];

  static const _titles = <String, List<String>>{
    'construction': [
      'Məktəb binasının dam örtüyünün yenilənməsi işləri',
      'Yol infrastrukturunun cari təmiri və asfaltlanması',
      'Su anbarı ərazisində beton işlərinin görülməsi',
      'İnzibati binanın fasad və istilik izolyasiyası işləri',
      'Uşaq bağçasının əsaslı təmiri',
    ],
    'it': [
      'Server avadanlığı və lisenziyalı proqram təminatının alınması',
      'Kibertəhlükəsizlik monitorinqi xidmətlərinin satın alınması',
      'Mobil tətbiqin hazırlanması və texniki dəstək xidmətləri',
      'Ofis kompüterləri və periferiya qurğularının alınması',
    ],
    'medical': [
      'Diaqnostika avadanlığının texniki xidməti',
      'Dərman preparatlarının satın alınması',
      'Stomatoloji avadanlıq və materialların alınması',
    ],
    'transport': [
      'Xidməti nəqliyyat vasitələrinin icarəsi',
      'Avtobusların texniki baxış və təmir xidmətləri',
      'Təkər və akkumulyatorların satın alınması',
    ],
    'food': [
      'Təhsil müəssisələri üçün ərzaq məhsullarının satın alınması',
      'Kənd təsərrüfatı üçün gübrə və toxum alınması',
      'Xəstəxana yeməkxanası üçün qida təchizatı',
    ],
    'furniture': [
      'Dəftərxana ləvazimatlarının illik təchizatı',
      'Təsərrüfat mallarının və təmizlik vasitələrinin alınması',
      'Kitabxana üçün rəf və oxu masalarının alınması',
    ],
    'security': [
      'Yanğınsöndürmə sistemlərinin quraşdırılması',
      'Giriş-nəzarət sisteminin yenilənməsi',
    ],
    'energy': [
      'Elektrik şəbəkəsinin modernləşdirilməsi işləri',
      'Günəş panellərinin quraşdırılması',
      'Qazanxana avadanlığının təmiri',
    ],
    'services': [
      'Audit və maliyyə konsaltinq xidmətlərinin satın alınması',
      'Tərcümə xidmətlərinin göstərilməsi',
      'Təlim və peşəkar inkişaf proqramlarının təşkili',
    ],
    'other': [
      'Müxtəlif təsərrüfat mallarının satın alınması',
      'Poliqrafiya məhsullarının çapı',
      'Bayram tədbirlərinin təşkili xidmətləri',
      'Xüsusi geyim forma və ayaqqabıların alınması',
      'Tullantıların daşınması xidmətləri',
      'Reklam lövhələrinin hazırlanması',
    ],
  };

  /// Kateqoriyaların çəkisi (saytdakı paylanmaya yaxın).
  static const _weights = {
    'other': 30,
    'construction': 18,
    'it': 10,
    'transport': 9,
    'food': 8,
    'furniture': 7,
    'medical': 6,
    'energy': 5,
    'security': 4,
    'services': 3,
  };

  static const _types = ['open', 'open', 'open', 'openTwoStage', 'quotation', 'quotation', 'proposals'];

  static DateTime _at(int dayOffset, int hour, [int minute = 0]) {
    final d = DateTime(anchor.year, anchor.month, anchor.day).add(Duration(days: dayOffset));
    return DateTime(d.year, d.month, d.day, hour, minute);
  }

  static List<TenderDocumentModel> _docs(String id, Random r) => [
        TenderDocumentModel(name: 'Tender_elani_$id.pdf', size: 600 * 1024 + r.nextInt(1400 * 1024), url: 'https://etender.gov.az/docs/$id/elan.pdf'),
        if (r.nextBool())
          TenderDocumentModel(name: 'Texniki_tapsiriq_$id.docx', size: 200 * 1024 + r.nextInt(900 * 1024), url: 'https://etender.gov.az/docs/$id/tt.docx'),
      ];

  static List<TenderModel> _generate() {
    final r = Random(42);
    final raw = <_Raw>[
      // Dizayndakı əsas nümunələr — ən yeni elanlar.
      _Raw('construction', 'Müəssisənin inzibati binasında əsaslı təmir və bərpa işlərinin satın alınması', 'Dövlət Satınalmaları Agentliyi', 124500, _at(-2, 9, 30), _at(18, 17), 'open'),
      _Raw('it', 'Elektron sənəd dövriyyəsi sisteminin işlənib hazırlanması və tətbiqi', 'Rəqəmsal İnkişaf Mərkəzi', 68400, _at(-1, 11, 15), _at(2, 18), 'proposals'),
      _Raw('medical', 'Tibbi sərf materiallarının və laboratoriya reagentlərinin satın alınması', 'Mərkəzi Klinika PHŞ', 92300, _at(-1, 14, 40), _at(10, 17), 'open'),
      _Raw('furniture', 'Ümumtəhsil məktəbləri üçün partaların və ofis mebelinin satın alınması', 'Regional Təhsil İdarəsi', 31800, _at(0, 8, 10), _at(1, 17), 'quotation'),
      _Raw('transport', 'Avtomobil parkı üçün ehtiyat hissələrinin və sürtkü yağlarının alınması', 'Nəqliyyat Xidmətləri İdarəsi', 54000, _at(0, 10, 5), _at(21, 17), 'open'),
      _Raw('security', 'Yarımstansiyaların fiziki mühafizəsi və videomüşahidə xidmətləri', 'Enerji Təchizatı ASC', 79200, _at(0, 12, 20), _at(5, 12), 'openTwoStage'),
      _Raw('construction', 'Sumqayıt şəhərində əsaslı təmir işləri', 'Sumqayıt Şəhər İcra Hakimiyyəti', 215000, _at(0, 13, 0), _at(14, 17), 'open'),
    ];

    final bag = [for (final e in _weights.entries) ...List.filled(e.value, e.key)];
    for (var i = 0; i < 58; i++) {
      final cat = bag[r.nextInt(bag.length)];
      final titles = _titles[cat]!;
      final title = titles[r.nextInt(titles.length)];
      final published = _at(-r.nextInt(26), 8 + r.nextInt(9), r.nextInt(4) * 15);
      // Bəziləri artıq bitib, bəziləri təcili.
      final deadline = published.add(Duration(days: 3 + r.nextInt(28))).copyWith(hour: r.nextBool() ? 17 : 18, minute: 0);
      final budget = r.nextInt(10) < 2 ? null : ((5 + r.nextInt(400)) * 1000 + r.nextInt(10) * 100).toDouble();
      raw.add(_Raw(cat, title, _orgs[r.nextInt(_orgs.length)], budget, published, deadline, _types[r.nextInt(_types.length)]));
    }

    raw.sort((a, b) => a.published.compareTo(b.published));
    const firstId = 363040;
    return [
      for (var i = 0; i < raw.length; i++)
        () {
          final x = raw[i];
          final id = '${firstId + i}';
          return TenderModel(
            id: id,
            title: x.title,
            organization: x.org,
            category: CategoryCode.fromKey(x.cat),
            type: ProcurementType.fromKey(x.type),
            publishedAt: x.published,
            deadline: x.deadline,
            openingAt: x.deadline.add(const Duration(days: 1)).copyWith(hour: 11, minute: 0),
            budget: x.budget,
            location: _locations[i % _locations.length],
            sourceUrl: 'https://etender.gov.az/main/competition/detail/$id',
            voen: '${1400000000 + i * 7919}',
            documentNumber: 'T-$id',
            viewFee: 50,
            participationFee: x.budget == null ? null : x.budget! * .01,
            documents: _docs(id, r),
            hiddenContacts: HiddenContacts(people: contacts.length, left: 50),
            lots: [TenderLot(name: x.title, quantity: '1', unit: 'dəst')],
            lotCount: 1,
          );
        }(),
    ];
  }
}

class _Raw {
  _Raw(this.cat, this.title, this.org, this.budget, this.published, this.deadline, this.type);

  final String cat;
  final String title;
  final String org;
  final double? budget;
  final DateTime published;
  final DateTime deadline;
  final String type;
}
