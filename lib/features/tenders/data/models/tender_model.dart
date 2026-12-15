import '../../domain/entities/tender.dart';
import '../../domain/entities/tender_category.dart';
import '../../domain/entities/tender_stats.dart';

/// API-dən gələn tender (JSON ↔ model ↔ entity).
class TenderModel {
  const TenderModel({
    required this.id,
    required this.title,
    required this.organization,
    required this.category,
    required this.procurementType,
    required this.publishedAt,
    required this.deadline,
    this.openingAt,
    this.budget,
    this.location,
    this.sourceUrl,
    this.documents = const [],
  });

  factory TenderModel.fromJson(Map<String, dynamic> json) => TenderModel(
        id: json['id'].toString(),
        title: json['title'] as String,
        organization: json['organization'] as String,
        category: json['category'] as String,
        procurementType: json['procurement_type'] as String,
        publishedAt: DateTime.parse(json['published_at'] as String),
        deadline: DateTime.parse(json['deadline'] as String),
        openingAt: json['opening_at'] == null ? null : DateTime.parse(json['opening_at'] as String),
        budget: (json['budget'] as num?)?.toDouble(),
        location: json['location'] as String?,
        sourceUrl: json['source_url'] as String?,
        documents: [
          for (final d in (json['documents'] as List<dynamic>? ?? const []))
            TenderDocumentModel.fromJson(d as Map<String, dynamic>),
        ],
      );

  final String id;
  final String title;
  final String organization;
  final String category;
  final String procurementType;
  final DateTime publishedAt;
  final DateTime deadline;
  final DateTime? openingAt;
  final double? budget;
  final String? location;
  final String? sourceUrl;
  final List<TenderDocumentModel> documents;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'organization': organization,
        'category': category,
        'procurement_type': procurementType,
        'published_at': publishedAt.toIso8601String(),
        'deadline': deadline.toIso8601String(),
        'opening_at': openingAt?.toIso8601String(),
        'budget': budget,
        'location': location,
        'source_url': sourceUrl,
        'documents': documents.map((d) => d.toJson()).toList(),
      };

  Tender toEntity() => Tender(
        id: id,
        title: title,
        organization: organization,
        category: CategoryCode.fromKey(category),
        type: ProcurementType.fromKey(procurementType),
        publishedAt: publishedAt,
        deadline: deadline,
        openingAt: openingAt,
        budget: budget,
        location: location,
        sourceUrl: sourceUrl,
        documents: documents.map((d) => d.toEntity()).toList(growable: false),
      );
}

class TenderDocumentModel {
  const TenderDocumentModel({required this.name, required this.size, required this.url});

  factory TenderDocumentModel.fromJson(Map<String, dynamic> json) => TenderDocumentModel(
        name: json['name'] as String,
        size: (json['size'] as num).toInt(),
        url: json['url'] as String,
      );

  final String name;
  final int size;
  final String url;

  Map<String, dynamic> toJson() => {'name': name, 'size': size, 'url': url};

  TenderDocument toEntity() => TenderDocument(name: name, sizeBytes: size, url: url);
}

class TenderStatsModel {
  const TenderStatsModel({
    required this.active,
    required this.newToday,
    required this.urgent,
    required this.lastSyncedAt,
  });

  factory TenderStatsModel.fromJson(Map<String, dynamic> json) => TenderStatsModel(
        active: (json['active'] as num).toInt(),
        newToday: (json['new_today'] as num).toInt(),
        urgent: (json['urgent'] as num).toInt(),
        lastSyncedAt: DateTime.parse(json['last_synced_at'] as String),
      );

  final int active;
  final int newToday;
  final int urgent;
  final DateTime lastSyncedAt;

  TenderStats toEntity() => TenderStats(active: active, newToday: newToday, urgent: urgent, lastSyncedAt: lastSyncedAt);
}
