import '../../../../core/errors/failure.dart';
import '../../../../core/utils/json_x.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/entities/account_deletion.dart';

/// Hesabın silinməsinin cavabları (docs/MOBILE-API.md, «Deleting the account»).
abstract final class AccountDeletionJson {
  static AccountDeletion info(Json json) => AccountDeletion(
        refusal: json.flag('may_delete') ? null : _refusal(json),
        title: json.text('title'),
        message: json.text('message'),
        erase: _lines(json['erase']),
        keep: _lines(json['keep']),
        planNote: json.object('plan')?.text('note'),
        teamNote: json.object('team')?.text('note'),
        note: json.text('note'),
      );

  static AccountDeleted deleted(Json json) => AccountDeleted(
        AccountClosed(message: json.text('message') ?? '', note: json.text('note') ?? ''),
      );

  /// Gözlənilən rəddlər ekranda qalır, qalan xətalar olduğu kimi ötürülür.
  static DeletionAnswer refused(AppException e) {
    final data = e.data ?? const {};
    return switch ((e.code, e.message)) {
      (FailureCode.rejected, final message?) when data['field'] == 'password' => PasswordRefused(message),
      (FailureCode.rateLimited, final message?) => PasswordRefused(
          message,
          retryAfter: Duration(seconds: data.integer('retry_after_seconds') ?? 0),
        ),
      // 409: komandada üzvlər var.
      (FailureCode.rejected, final message) when data['refusal'] != null =>
        DeletionBlocked(AccountDeletion(refusal: _refusal(data), message: message)),
      // 403 burada paketə aid deyil: bu hesab tətbiqdən silinmir.
      (FailureCode.subscriptionRequired, final message) =>
        DeletionBlocked(AccountDeletion(refusal: DeletionRefusal.other, message: message)),
      _ => throw e,
    };
  }

  static DeletionRefusal _refusal(Json json) =>
      json.text('refusal') == 'team' ? DeletionRefusal.team : DeletionRefusal.other;

  static List<String> _lines(Object? value) => value is List ? value.whereType<String>().toList(growable: false) : const [];
}
