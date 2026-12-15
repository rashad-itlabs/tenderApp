import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/entities/app_notification.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.isRead,
    this.channels = const [],
    this.tenderId,
    this.tenderTitle,
    this.category,
    this.organization,
    this.count,
    this.planName,
    this.date,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) => NotificationModel(
        id: json['id'] as String,
        type: json['type'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
        isRead: json['is_read'] as bool? ?? false,
        channels: (json['channels'] as List<dynamic>? ?? const []).cast<String>(),
        tenderId: json['tender_id'] as String?,
        tenderTitle: json['tender_title'] as String?,
        category: json['category'] as String?,
        organization: json['organization'] as String?,
        count: (json['count'] as num?)?.toInt(),
        planName: json['plan'] as String?,
        date: json['date'] == null ? null : DateTime.parse(json['date'] as String),
      );

  final String id;
  final String type;
  final DateTime createdAt;
  final bool isRead;
  final List<String> channels;
  final String? tenderId;
  final String? tenderTitle;
  final String? category;
  final String? organization;
  final int? count;
  final String? planName;
  final DateTime? date;

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
        id: id,
        type: type,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
        channels: channels,
        tenderId: tenderId,
        tenderTitle: tenderTitle,
        category: category,
        organization: organization,
        count: count,
        planName: planName,
        date: date,
      );

  AppNotification toEntity() => AppNotification(
        id: id,
        type: NotificationType.fromKey(type),
        createdAt: createdAt,
        isRead: isRead,
        channels: {
          for (final c in channels)
            if (c == 'whatsapp') NotificationChannel.whatsapp else NotificationChannel.email,
        },
        tenderId: tenderId,
        tenderTitle: tenderTitle,
        category: category == null ? null : CategoryCode.fromKey(category!),
        organization: organization,
        count: count,
        planName: planName,
        date: date,
      );
}
