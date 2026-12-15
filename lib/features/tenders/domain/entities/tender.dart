import 'package:equatable/equatable.dart';

import 'tender_category.dart';

enum ProcurementType {
  open,
  openTwoStage,
  quotation,
  proposals,
  closed,
  singleSource;

  static ProcurementType fromKey(String key) =>
      ProcurementType.values.firstWhere((e) => e.name == key, orElse: () => ProcurementType.open);
}

enum TenderStatus { active, urgent, expired }

class TenderDocument extends Equatable {
  const TenderDocument({required this.name, required this.sizeBytes, required this.url});

  final String name;
  final int sizeBytes;
  final String url;

  String get extension => name.contains('.') ? name.split('.').last.toUpperCase() : '';

  String get sizeLabel => sizeBytes >= 1024 * 1024
      ? '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB'
      : '${(sizeBytes / 1024).round()} KB';

  @override
  List<Object?> get props => [name, sizeBytes, url];
}

class Tender extends Equatable {
  const Tender({
    required this.id,
    required this.title,
    required this.organization,
    required this.category,
    required this.type,
    required this.publishedAt,
    required this.deadline,
    this.openingAt,
    this.budget,
    this.location,
    this.sourceUrl,
    this.documents = const [],
  });

  /// Son müraciətə 3 gündən az qalıbsa — təcili.
  static const urgentThreshold = Duration(days: 3);

  final String id;
  final String title;
  final String organization;
  final CategoryCode category;
  final ProcurementType type;
  final DateTime publishedAt;
  final DateTime deadline;
  final DateTime? openingAt;

  /// AZN. `null` — büdcə açıqlanmayıb.
  final double? budget;
  final String? location;
  final String? sourceUrl;
  final List<TenderDocument> documents;

  bool get hasBudget => budget != null;

  TenderStatus statusAt(DateTime now) {
    if (!deadline.isAfter(now)) return TenderStatus.expired;
    if (deadline.difference(now) <= urgentThreshold) return TenderStatus.urgent;
    return TenderStatus.active;
  }

  /// Təqvim günləri ilə: 0 — bugün, 1 — sabah, mənfi — bitib.
  int calendarDaysLeft(DateTime now) {
    final a = DateTime(now.year, now.month, now.day);
    final b = DateTime(deadline.year, deadline.month, deadline.day);
    return b.difference(a).inDays;
  }

  /// Dərc tarixindən son müraciətə qədər keçən vaxtın payı (0..1).
  double elapsedFraction(DateTime now) {
    final total = deadline.difference(publishedAt).inSeconds;
    if (total <= 0) return 1;
    return (now.difference(publishedAt).inSeconds / total).clamp(0, 1).toDouble();
  }

  @override
  List<Object?> get props => [id, title, organization, category, type, publishedAt, deadline, openingAt, budget, location, sourceUrl, documents];
}
