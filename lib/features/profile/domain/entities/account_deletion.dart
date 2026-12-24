import 'package:equatable/equatable.dart';

import '../../../auth/domain/entities/user.dart';

/// Hesabı indi niyə silmək olmaz.
enum DeletionRefusal {
  /// Komandanın rəhbəridir və komandada başqa üzvlər var.
  team,
  other,
}

/// Silməkdən əvvəl göstərilənlər. Bütün mətnlər serverindir, tətbiq öz siyahısını yazmır.
class AccountDeletion extends Equatable {
  const AccountDeletion({
    this.refusal,
    this.title,
    this.message,
    this.erase = const [],
    this.keep = const [],
    this.planNote,
    this.teamNote,
    this.note,
  });

  /// `null` — silmək olar.
  final DeletionRefusal? refusal;

  /// Yalnız silmək olmayanda: başlıq və nə etmək lazım olduğu.
  final String? title;
  final String? message;

  /// "Silinəcək" və "Qalacaq" siyahılarının sətirləri.
  final List<String> erase;
  final List<String> keep;

  /// Ödənilmiş paket hələ aktivdir.
  final String? planNote;

  /// Hesab komandadadır: üzv üçün — çıxandan sonra nə olacaq, rəhbər üçün — niyə silmək olmaz.
  final String? teamNote;

  /// Siyahıların altındakı sətir: 30 gün və bərpa.
  final String? note;

  @override
  List<Object?> get props => [refusal, title, message, erase, keep, planNote, teamNote, note];
}

/// Silmək sorğusunun cavabı.
sealed class DeletionAnswer extends Equatable {
  const DeletionAnswer();
}

/// Hesab bağlandı, bütün sessiyalar bitdi.
final class AccountDeleted extends DeletionAnswer {
  const AccountDeleted(this.closed);

  final AccountClosed closed;

  @override
  List<Object?> get props => [closed];
}

/// Şifrə boş və ya yanlışdır, ya da cəhdlər bitib: mətn şifrə sahəsinin altında göstərilir.
final class PasswordRefused extends DeletionAnswer {
  const PasswordRefused(this.message, {this.retryAfter = Duration.zero});

  final String message;

  /// Cəhdlər bitib: düymə bu qədər bağlı qalır.
  final Duration retryAfter;

  @override
  List<Object?> get props => [message, retryAfter];
}

/// Bu hesabı silmək olmaz (məsələn, komandaya yeni üzv qoşulub).
final class DeletionBlocked extends DeletionAnswer {
  const DeletionBlocked(this.reason);

  final AccountDeletion reason;

  @override
  List<Object?> get props => [reason];
}
