import '../../../../core/utils/json_x.dart';
import '../../../../core/utils/server_time.dart';
import '../../domain/entities/tender.dart';
import '../../domain/entities/tender_category.dart';
import '../../domain/entities/tender_stats.dart';
import 'category_names.dart';
import 'contacts_json.dart';
import 'tender_query.dart';

/// API-dən gələn tender. Siyahı, seçilmişlər və detal cavabları fərqli formadadır.
class TenderModel {
  const TenderModel({
    required this.id,
    required this.title,
    required this.organization,
    required this.category,
    this.titles = const {},
    this.type,
    this.isPrivate = false,
    this.isClosed = false,
    this.publishedAt,
    this.deadline,
    this.openingAt,
    this.budget,
    this.location,
    this.sourceUrl,
    this.voen,
    this.documentNumber,
    this.viewFee,
    this.participationFee,
    this.description,
    this.sourceCredit,
    this.documents = const [],
    this.contacts = const [],
    this.hiddenContacts,
    this.lots = const [],
    this.lotCount = 0,
    this.reminderOn = false,
  });

  /// `GET /api/tenders`, `/api/user/matching-tenders` və `/api/user/saved-tenders` sətri.
  factory TenderModel.fromListJson(Json json) => TenderModel(
        id: json['event_id'].toString(),
        title: json.text('event_name') ?? '',
        titles: _titles(json),
        organization: json.text('buyer_organization') ?? '',
        category: CategoryNames.parse(json['category']),
        type: TenderQuery.typeOf(json.integer('event_type')),
        isPrivate: json.text('sector') == 'private',
        // Yalnız seçilmişlərdə: nəticələnmiş və ya ləğv olunmuş tender.
        isClosed: json['archive'] != null,
        publishedAt: ServerTime.baku(json['publish_date']),
        deadline: ServerTime.baku(json['end_date']),
        budget: _positive(json.number('budget')),
        sourceUrl: _httpUrl(json.text('detail_url')),
        reminderOn: json.flag('remind'),
      );

  /// `GET /api/mobile/tenders/{id}`
  factory TenderModel.fromDetailJson(Json json) {
    final tender = json.object('tender') ?? const {};
    final external = tender.object('external') ?? const {};
    final lots = tender.objects('bom_lines').map(_lot).nonNulls.toList();
    return TenderModel(
      id: (json['event_id'] ?? tender['event_id']).toString(),
      title: tender.text('event_name') ?? '',
      titles: _titles(tender),
      organization: tender.text('buyer_organization') ?? '',
      category: CategoryNames.parse(tender['category']),
      type: tender.flag('is_external') ? null : TenderQuery.typeOf(tender.integer('event_type')),
      isPrivate: tender.text('sector') == 'private',
      isClosed: tender.flag('archived'),
      publishedAt: ServerTime.baku(tender['publish_date']),
      deadline: ServerTime.baku(tender['end_date']) ?? ServerTime.baku(external['bids_deadline']),
      openingAt: ServerTime.baku(tender['envelope_date']),
      budget: _positive(tender.number('budget')),
      location: tender.text('address') ?? external.text('location'),
      sourceUrl: _httpUrl(tender.text('etender_url')),
      voen: tender.text('voen'),
      documentNumber: tender.text('document_number'),
      viewFee: tender.number('view_fee'),
      participationFee: tender.number('participation_fee'),
      description: external.text('body_text') ?? _announcements(tender),
      sourceCredit: external.text('credit'),
      documents: [
        for (final d in external.objects('attachments'))
          if (_httpUrl(d.text('url')) case final url?) TenderDocumentModel(name: d.text('name') ?? url, url: url),
      ],
      contacts: [
        ...tender.objects('contact_persons').map(_stateContact),
        ...external.objects('contacts').map(_externalContact),
      ].nonNulls.toList(),
      hiddenContacts: ContactsJson.hidden(tender.object('contacts')),
      lots: lots,
      lotCount: tender.integer('bom_total_items') ?? lots.length,
      reminderOn: json.object('saved')?.flag('remind') ?? false,
    );
  }

  final String id;
  final String title;
  final Map<String, String> titles;
  final String organization;
  final CategoryCode category;
  final ProcurementType? type;
  final bool isPrivate;
  final bool isClosed;
  final DateTime? publishedAt;
  final DateTime? deadline;
  final DateTime? openingAt;
  final double? budget;
  final String? location;
  final String? sourceUrl;
  final String? voen;
  final String? documentNumber;
  final double? viewFee;
  final double? participationFee;
  final String? description;
  final String? sourceCredit;
  final List<TenderDocumentModel> documents;
  final List<TenderContact> contacts;
  final HiddenContacts? hiddenContacts;
  final List<TenderLot> lots;
  final int lotCount;
  final bool reminderOn;

  /// Server büdcəsi olmayan tenderi `0` ilə qaytarır.
  static double? _positive(double? value) => value != null && value > 0 ? value : null;

  static String? _httpUrl(String? url) =>
      url != null && (url.startsWith('https://') || url.startsWith('http://')) ? url : null;

  static Map<String, String> _titles(Json json) {
    final titles = json.object('title_i18n') ?? const {};
    return {
      for (final language in const ['az', 'ru', 'en']) language: ?titles.text(language),
    };
  }

  static String? _announcements(Json tender) {
    final texts = tender.objects('announcements').map((a) => a.text('text')).nonNulls;
    return texts.isEmpty ? null : texts.join('\n\n');
  }

  static TenderContact? _stateContact(Json json) {
    final name = json.text('fullName');
    final contact = json.text('contact');
    final isEmail = contact?.contains('@') ?? false;
    final phone = json.text('phoneNumber') ?? (isEmail ? null : contact);
    if (name == null && phone == null && contact == null) return null;
    return TenderContact(
      name: name ?? phone ?? contact!,
      position: json.text('position'),
      phone: phone,
      email: isEmail ? contact : null,
    );
  }

  static TenderContact? _externalContact(Json json) {
    final phone = json.text('phone');
    final email = json.text('email');
    final name = json.text('name') ?? phone ?? email;
    if (name == null) return null;
    return TenderContact(name: name, position: json.text('position'), phone: phone, email: email);
  }

  static TenderLot? _lot(Json json) {
    final name = json.text('name') ?? json.text('description');
    if (name == null) return null;
    final quantity = json.number('quantity');
    final description = json.text('description');
    return TenderLot(
      name: name,
      description: description == name ? null : description,
      // 12.0 → "12", 2.5 → "2.5"
      quantity: quantity == null
          ? null
          : quantity == quantity.roundToDouble()
              ? quantity.round().toString()
              : quantity.toString(),
      unit: json.text('unitOfMeasure'),
    );
  }

  TenderModel copyWith({bool? reminderOn}) => TenderModel(
        id: id,
        title: title,
        titles: titles,
        organization: organization,
        category: category,
        type: type,
        isPrivate: isPrivate,
        isClosed: isClosed,
        publishedAt: publishedAt,
        deadline: deadline,
        openingAt: openingAt,
        budget: budget,
        location: location,
        sourceUrl: sourceUrl,
        voen: voen,
        documentNumber: documentNumber,
        viewFee: viewFee,
        participationFee: participationFee,
        description: description,
        sourceCredit: sourceCredit,
        documents: documents,
        contacts: contacts,
        hiddenContacts: hiddenContacts,
        lots: lots,
        lotCount: lotCount,
        reminderOn: reminderOn ?? this.reminderOn,
      );

  Tender toEntity() => Tender(
        id: id,
        title: title,
        titles: titles,
        organization: organization,
        category: category,
        type: type,
        isPrivate: isPrivate,
        isClosed: isClosed,
        publishedAt: publishedAt,
        deadline: deadline,
        openingAt: openingAt,
        budget: budget,
        location: location,
        sourceUrl: sourceUrl,
        voen: voen,
        documentNumber: documentNumber,
        viewFee: viewFee,
        participationFee: participationFee,
        description: description,
        sourceCredit: sourceCredit,
        documents: documents.map((d) => d.toEntity()).toList(growable: false),
        contacts: contacts,
        hiddenContacts: hiddenContacts,
        lots: lots,
        lotCount: lotCount,
        reminderOn: reminderOn,
      );
}

class TenderDocumentModel {
  const TenderDocumentModel({required this.name, required this.url, this.size});

  final String name;
  final String url;
  final int? size;

  TenderDocument toEntity() => TenderDocument(name: name, url: url, sizeBytes: size);
}

class TenderStatsModel {
  const TenderStatsModel({
    required this.active,
    required this.newToday,
    required this.urgent,
    this.lastSyncedAt,
  });

  final int active;
  final int newToday;
  final int urgent;
  final DateTime? lastSyncedAt;

  TenderStats toEntity() => TenderStats(active: active, newToday: newToday, urgent: urgent, lastSyncedAt: lastSyncedAt);
}
