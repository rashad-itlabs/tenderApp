import 'package:equatable/equatable.dart';

/// Saytdakı 10 kateqoriya. Adlar UI-da lokallaşdırılır, serverdəki adları `CategoryNames`-dədir.
enum CategoryCode {
  construction,
  it,
  medical,
  transport,
  food,
  furniture,
  security,
  energy,
  services,
  other;

  static CategoryCode fromKey(String key) =>
      CategoryCode.values.firstWhere((e) => e.name == key, orElse: () => CategoryCode.other);
}

class TenderCategory extends Equatable {
  const TenderCategory({required this.code, required this.tenderCount});

  final CategoryCode code;
  final int tenderCount;

  @override
  List<Object?> get props => [code, tenderCount];
}
