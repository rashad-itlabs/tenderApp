import 'package:equatable/equatable.dart';

import '../../../tenders/domain/entities/tender_category.dart';

enum NotificationType {
  newTender,
  deadlineSoon,

  /// Saxlanılan tenderin son tarixi dəyişib və ya tender yenidən elan olunub.
  deadlineChanged,
  subscription,

  /// Paketin bitməsinə 3 gün və ya 1 gün qalıb.
  planEnding,
  profile;

  bool get isTenderRelated => this == newTender || this == deadlineSoon || this == deadlineChanged;
}

enum NotificationChannel { email, whatsapp }

/// Bildiriş. Mətnlər tipə görə UI-da lokallaşdırılır; tender adları isə data-dır.
class AppNotification extends Equatable {
  const AppNotification({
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

  /// deadlineSoon: neçə tender.
  final int? count;

  /// subscription: paket kodu (starter/pro/enterprise).
  final String? planName;

  /// deadlineSoon: son tarix; subscription: paketin bitdiyi gün.
  final DateTime? date;

  /// Serverin bildirişi: mətnləri hazırdır (müştərinin dilində), UI onları olduğu kimi göstərir.
  final String? title;
  final String? body;

  AppNotification copyWith({bool? isRead}) => AppNotification(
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

  @override
  List<Object?> get props =>
      [id, type, createdAt, isRead, channels, tenderId, tenderTitle, category, organization, count, planName, date, title, body];
}
