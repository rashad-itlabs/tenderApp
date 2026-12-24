import 'package:equatable/equatable.dart';

import 'subscription_plan.dart';

/// İndi ödənilən paketin qalan günləri necə saxlanır.
enum KeptHow {
  /// Pulsuz günlərin qalanı paketə əlavə olunur (`days_kept`).
  free,

  /// Eyni paket yenidən: qalan günlər itmir (`days_kept_paid`, `same`).
  same,

  /// Başqa paket: qalan günlərin dəyəri yeni paketin günlərinə çevrilir (`money`).
  money,
}

/// Paket indi ödənilsə, nə vaxta qədər açıq olacaq.
class KeptDays extends Equatable {
  const KeptDays({required this.how, required this.end, this.from, this.left = 0, this.days = 0});

  final KeptHow how;

  /// Paketin bitəcəyi an (server Bakı vaxtı ilə verir).
  final DateTime end;

  /// [KeptHow.money]: hansı paketin günləri qalıb, neçə gün qalıb və yeni paketdə neçə gün edir.
  final PlanCode? from;
  final int left;
  final int days;

  @override
  List<Object?> get props => [how, end, from, left, days];
}

/// `GET /api/mobile/account` cavabından ödəniş ekranlarına lazım olanlar.
class PlanTerms extends Equatable {
  const PlanTerms({this.teamMember = false, this.free = const {}, this.paid = const {}});

  /// Komandanın dəvəti ilə gələn hesab: paketi komandanın rəhbəri idarə edir,
  /// paket ekranı göstərilmir (server ödənişi 403 ilə rədd edir).
  final bool teamMember;

  /// `days_kept`: pulsuz günlərdə ödənilən paket dövrə görə nə vaxt bitəcək.
  final Map<BillingPeriod, KeptDays> free;

  /// `days_kept_paid`: işləyən paketin qalan günləri, paket və dövrə görə.
  final Map<PlanCode, Map<BillingPeriod, KeptDays>> paid;

  /// Saytdakı kimi: əvvəl işləyən paketin günləri, sonra pulsuz günlər.
  KeptDays? kept(PlanCode plan, BillingPeriod period) => paid[plan]?[period] ?? free[period];

  @override
  List<Object?> get props => [teamMember, free, paid];
}
