part of 'contact_opens_bloc.dart';

sealed class ContactOpensEvent extends Equatable {
  const ContactOpensEvent();

  @override
  List<Object?> get props => [];
}

/// Siyahı ilə birlikdə gələn say.
final class ContactOpensCounted extends ContactOpensEvent {
  const ContactOpensCounted(this.used);

  final int used;

  @override
  List<Object?> get props => [used];
}

/// "Əlaqələri aç" düyməsi və xətadan sonra təkrar.
final class ContactOpenRequested extends ContactOpensEvent {
  const ContactOpenRequested(this.row);

  final ContactRow row;

  @override
  List<Object?> get props => [row];
}
