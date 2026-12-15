import '../../../tenders/domain/entities/tender_category.dart';

class CategoryModel {
  const CategoryModel({required this.code, required this.activeCount});

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      CategoryModel(code: json['code'] as String, activeCount: (json['active_count'] as num).toInt());

  final String code;
  final int activeCount;

  Map<String, dynamic> toJson() => {'code': code, 'active_count': activeCount};

  TenderCategory toEntity() => TenderCategory(code: CategoryCode.fromKey(code), activeCount: activeCount);
}
