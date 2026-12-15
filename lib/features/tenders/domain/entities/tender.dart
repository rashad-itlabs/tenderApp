import 'package:equatable/equatable.dart';

import 'tender_category.dart';

enum ProcurementType {
  open,
  openTwoStage,
  quotation,
  proposals;

  static ProcurementType fromKey(String key) =>
      ProcurementType.values.firstWhere((e) => e.name == key, orElse: () => ProcurementType.open);
}

enum TenderStatus { active, urgent, expired }

class TenderDocument extends Equatable {
  const TenderDocument({required this.name, required this.url, this.sizeBytes});

  final String name;
  final String url;

  /// `null` — mənbə ölçünü göstərmir.
  final int? sizeBytes;

  String get extension => name.contains('.') ? name.split('.').last.toUpperCase() : '';

  String? get sizeLabel => switch (sizeBytes) {
        null => null,
        >= 1024 * 1024 => '${(sizeBytes! / (1024 * 1024)).toStringAsFixed(1)} MB',
        _ => '${(sizeBytes! / 1024).round()} KB',
      };

  @override
  List<Object?> get props => [name, url, sizeBytes];
}

class TenderContact extends Equatable {
  const TenderContact({required this.name, this.position, this.phone, this.email});

  final String name;
  final String? position;
  final String? phone;
  final String? email;

  @override
  List<Object?> get props => [name, position, phone, email];
}

/// Satın alınan mal və ya xidmət sətri.
class TenderLot extends Equatable {
  const TenderLot({required this.name, this.description, this.quantity, this.unit});

  final String name;
  final String? description;
  final String? quantity;
  final String? unit;

  String? get amount => quantity == null ? null : [quantity!, ?unit].join(' ');

  @override
  List<Object?> get props => [name, description, quantity, unit];
}

class Tender extends Equatable {
  const Tender({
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
    this.lots = const [],
    this.lotCount = 0,
    this.reminderOn = false,
  });

  /// Son müraciətə 3 gündən az qalıbsa — təcili.
  static const urgentThreshold = Duration(days: 3);

  final String id;
  final String title;

  /// Başlığın yoxlanılmış tərcümələri: dil kodu → mətn.
  final Map<String, String> titles;
  final String organization;
  final CategoryCode category;

  /// `null` — satınalma növü məlum deyil (özəl tenderlər).
  final ProcurementType? type;

  /// Dövlət portalından deyil, özəl şirkətin elanıdır.
  final bool isPrivate;

  /// Son tarixdən asılı olmayaraq bitib: nəticələnib, ləğv olunub və ya arxivə düşüb.
  final bool isClosed;
  final DateTime? publishedAt;

  /// Özəl elanlarda göstərilməyə bilər.
  final DateTime? deadline;
  final DateTime? openingAt;

  /// AZN. `null` — büdcə açıqlanmayıb.
  final double? budget;
  final String? location;
  final String? sourceUrl;

  // Yalnız detal səhifəsində dolu olan sahələr.
  final String? voen;
  final String? documentNumber;
  final double? viewFee;
  final double? participationFee;
  final String? description;

  /// Mətnin müəllifi (lisenziyaya görə mətnin altında göstərilməlidir).
  final String? sourceCredit;
  final List<TenderDocument> documents;
  final List<TenderContact> contacts;
  final List<TenderLot> lots;

  /// Cəmi sətir sayı; [lots] yalnız ilk hissə ola bilər.
  final int lotCount;

  /// Bu tender üzrə xatırlatma aktivdir.
  final bool reminderOn;

  bool get hasBudget => budget != null;

  String titleFor(String languageCode) => titles[languageCode] ?? title;

  TenderStatus statusAt(DateTime now) {
    final end = deadline;
    if (isClosed) return TenderStatus.expired;
    if (end == null) return TenderStatus.active;
    if (!end.isAfter(now)) return TenderStatus.expired;
    if (end.difference(now) <= urgentThreshold) return TenderStatus.urgent;
    return TenderStatus.active;
  }

  /// Təqvim günləri ilə: 0 — bugün, 1 — sabah, mənfi — bitib. Son tarix yoxdursa `null`.
  int? calendarDaysLeft(DateTime now) {
    final end = deadline;
    if (end == null) return null;
    final a = DateTime.utc(now.year, now.month, now.day);
    final b = DateTime.utc(end.year, end.month, end.day);
    return b.difference(a).inDays;
  }

  /// Dərc tarixindən son müraciətə qədər keçən vaxtın payı (0..1).
  double elapsedFraction(DateTime now) {
    final start = publishedAt;
    final end = deadline;
    if (start == null || end == null) return 0;
    final total = end.difference(start).inSeconds;
    if (total <= 0) return 1;
    return (now.difference(start).inSeconds / total).clamp(0, 1).toDouble();
  }

  @override
  List<Object?> get props => [
        id,
        title,
        titles,
        organization,
        category,
        type,
        isPrivate,
        isClosed,
        publishedAt,
        deadline,
        openingAt,
        budget,
        location,
        sourceUrl,
        voen,
        documentNumber,
        viewFee,
        participationFee,
        description,
        sourceCredit,
        documents,
        contacts,
        lots,
        lotCount,
        reminderOn,
      ];
}
