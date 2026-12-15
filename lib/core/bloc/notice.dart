import 'package:equatable/equatable.dart';

/// Bir dəfəlik UI hadisəsi (snackbar, naviqasiya və s.).
///
/// Hər nüsxə unikaldır: eyni mesaj ardıcıl iki dəfə gəlsə belə
/// `BlocListener` yenidən işə düşür.
final class Notice<T> extends Equatable {
  Notice(this.value) : _id = _seq++;

  static int _seq = 0;

  final T value;
  final int _id;

  @override
  List<Object?> get props => [value, _id];
}
