part of 'tender_detail_bloc.dart';

final class TenderDetailState extends Equatable {
  const TenderDetailState({
    this.status = LoadStatus.initial,
    this.tender,
    this.followed = false,
    this.failure,
    this.followNotice,
    this.helpStatus = FormStatus.initial,
    this.helpSent,
    this.contactsStatus = FormStatus.initial,
    this.contacts,
    this.actionFailure,
  });

  final LoadStatus status;
  final Tender? tender;
  final bool followed;

  /// Yükləmə xətası.
  final Failure? failure;

  /// Xatırlatma dəyişdi: `true` — aktiv, `false` — dayandırıldı.
  final Notice<bool>? followNotice;
  final FormStatus helpStatus;

  /// Kömək müraciəti göndərildi.
  final Notice<void>? helpSent;
  final FormStatus contactsStatus;

  /// Düymədən sonra gələn əlaqələr və ya imtina.
  final ContactsAnswer? contacts;
  final Notice<Failure>? actionFailure;

  TenderDetailState copyWith({
    LoadStatus? status,
    Tender? tender,
    bool? followed,
    Failure? failure,
    Notice<bool>? followNotice,
    FormStatus? helpStatus,
    Notice<void>? helpSent,
    FormStatus? contactsStatus,
    ContactsAnswer? contacts,
    Notice<Failure>? actionFailure,
  }) {
    return TenderDetailState(
      status: status ?? this.status,
      tender: tender ?? this.tender,
      followed: followed ?? this.followed,
      failure: failure ?? this.failure,
      followNotice: followNotice ?? this.followNotice,
      helpStatus: helpStatus ?? this.helpStatus,
      helpSent: helpSent ?? this.helpSent,
      contactsStatus: contactsStatus ?? this.contactsStatus,
      contacts: contacts ?? this.contacts,
      actionFailure: actionFailure ?? this.actionFailure,
    );
  }

  @override
  List<Object?> get props => [
        status,
        tender,
        followed,
        failure,
        followNotice,
        helpStatus,
        helpSent,
        contactsStatus,
        contacts,
        actionFailure,
      ];
}
