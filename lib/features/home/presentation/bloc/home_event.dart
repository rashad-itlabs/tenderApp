part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

/// Aşağı dartıb yeniləmə və ya xarici dəyişiklik.
final class HomeRefreshed extends HomeEvent {
  const HomeRefreshed({this.completer});

  /// "Aşağı dartıb yenilə" göstəricisini dayandırmaq üçün.
  final Completer<void>? completer;
}
