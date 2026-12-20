part of 'contact_opens_bloc.dart';

final class ContactOpensState extends Equatable {
  const ContactOpensState({this.opened = const {}, this.used = 0, this.row, this.result});

  /// Bu ekranda açılanlar ([ContactRow.openKey]).
  final Set<String> opened;

  /// Bu gün açılmış təşkilatların sayı.
  final int used;

  /// Pəncərədəki sətir.
  final ContactRow? row;

  /// [row]-un cavabı; `null` — hələ gəlməyib.
  final Result<ContactsAnswer>? result;

  bool isOpened(ContactRow row) => row.opened || opened.contains(row.openKey);

  ContactOpensState waitingFor(ContactRow row) => ContactOpensState(opened: opened, used: used, row: row);

  ContactOpensState copyWith({Set<String>? opened, int? used, Result<ContactsAnswer>? result}) => ContactOpensState(
        opened: opened ?? this.opened,
        used: used ?? this.used,
        row: row,
        result: result ?? this.result,
      );

  @override
  List<Object?> get props => [opened, used, row, result];
}
