import '../../../tenders/domain/entities/tender_category.dart';
import '../../domain/entities/app_notification.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.channels = const {},
    this.tenderId,
    this.tenderTitle,
    this.category,
    this.organization,
    this.count,
    this.planName,
    this.date,
    this.title,
    this.body,
  });

  final String id;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final Set<NotificationChannel> channels;
  final String? tenderId;
  final String? tenderTitle;
  final CategoryCode? category;
  final String? organization;
  final int? count;
  final String? planName;
  final DateTime? date;
  final String? title;
  final String? body;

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
        title: title,
        body: body,
      );

  AppNotification toEntity() => AppNotification(
        id: id,
        type: type,
        createdAt: createdAt,
        isRead: isRead,
        channels: channels,
        tenderId: tenderId,
        tenderTitle: tenderTitle,
        category: category,
        organization: organization,
        count: count,
        planName: planName,
        date: date,
        title: title,
        body: body,
      );
}
