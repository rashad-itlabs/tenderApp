part of 'restore_bloc.dart';

final class RestoreState extends Equatable {
  const RestoreState({this.status = FormStatus.initial, this.failure, this.restored});

  final FormStatus status;
  final Notice<Failure>? failure;

  /// Hesab bərpa olundu: serverin mətni.
  final Notice<String?>? restored;

  /// Bilet işlənib və ya vaxtı keçib: yalnız yenidən giriş kömək edir.
  bool get signInAgain => failure?.value.code == FailureCode.rejected;

  @override
  List<Object?> get props => [status, failure, restored];
}
