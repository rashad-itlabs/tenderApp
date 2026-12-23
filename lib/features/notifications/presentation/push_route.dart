import '../../../app/router/app_routes.dart';
import '../data/push_api.dart';

/// Push-a toxunanda açılan ekran (docs/MOBILE-API.md, §9): bir neçəsi birlikdədirsə,
/// siyahı; paketin bitməsi, tariflər; qalanı, tenderin öz ekranı.
String pushRoute(Map<String, String> data) {
  final count = int.tryParse(data['count'] ?? '') ?? 1;
  final tenderId = data['tender_id']?.trim() ?? '';
  if (count > 1) return AppRoutes.notifications;
  if (data['kind'] == 'plan_end') return AppRoutes.pricing;
  if (tenderId.isNotEmpty) return AppRoutes.tender(tenderId);
  return AppRoutes.notifications;
}

/// Push-un siyahıdakı bildirişi, oxunmuş sayılmaq üçün. Bir neçəsi birlikdədirsə,
/// `null`: siyahı açılır, hər biri orada oxunur.
String? pushNotificationId(Map<String, String> data) {
  final id = data['id']?.trim() ?? '';
  if (id.isEmpty || (int.tryParse(data['count'] ?? '') ?? 1) > 1) return null;
  return '${PushApi.idPrefix}$id';
}
