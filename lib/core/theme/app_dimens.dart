import 'package:flutter/widgets.dart';

abstract final class AppRadius {
  static const double card = 22;
  static const double tile = 14;
  static const double input = 16;
  static const double icon = 12;
  static const double sheet = 28;
  static const double header = 30;
  static const double pill = 999;

  static const BorderRadius cardAll = BorderRadius.all(Radius.circular(card));
  static const BorderRadius inputAll = BorderRadius.all(Radius.circular(input));
  static const BorderRadius tileAll = BorderRadius.all(Radius.circular(tile));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

abstract final class AppSpacing {
  static const double page = 20;
  static const double gap = 12;
  static const double section = 22;

  /// Üzən alt menyunun hündürlüyü (kənar boşluqlar daxil deyil).
  static const double navHeight = 68;
}
