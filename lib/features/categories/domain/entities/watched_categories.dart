import 'package:equatable/equatable.dart';

import '../../../tenders/domain/entities/tender_category.dart';

/// İstifadəçinin izlədiyi kateqoriyalar və paketinin icazə verdiyi say.
class WatchedCategories extends Equatable {
  const WatchedCategories({this.codes = const {}, this.limit});

  final Set<CategoryCode> codes;

  /// `null` — limitsiz.
  final int? limit;

  @override
  List<Object?> get props => [codes, limit];
}
