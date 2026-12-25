import 'package:flutter_test/flutter_test.dart';
import 'package:tender/features/subscription/data/models/subscription_models.dart';
import 'package:tender/features/subscription/domain/entities/subscription_plan.dart';

void main() {
  final plans = {
    for (final model in PlanModel.listFromJson({
      'starter': {'monthly_price': 99, 'yearly_price': 999, 'yearly_regular': 1188, 'max_categories': 1},
      'pro': {'monthly_price': 149, 'yearly_price': 1499, 'yearly_regular': 1788, 'max_categories': 3},
      'enterprise': {'monthly_price': 299, 'yearly_price': 2999, 'yearly_regular': 3588, 'max_categories': null},
    }))
      model.code: model.toEntity(),
  };

  List<(PlanFeatureType, int?, bool)> lines(PlanCode code) => [
        for (final f in plans[code]!.features) (f.type, f.value, f.included),
      ];

  test('Starter: 1 sahə üzrə məktub, bütün sahələr; fayllar yoxdur', () {
    expect(lines(PlanCode.starter), [
      (PlanFeatureType.letters, 1, true),
      (PlanFeatureType.allFields, null, true),
      (PlanFeatureType.filesFromPro, null, false),
    ]);
  });

  test('Pro: 3 sahə üzrə məktub və fayllar', () {
    expect(lines(PlanCode.pro), [
      (PlanFeatureType.letters, 3, true),
      (PlanFeatureType.allFields, null, true),
      (PlanFeatureType.files, null, true),
    ]);
  });

  test('Korporativ: bütün 10 sahə, fayllar və 5 nəfərlik panel', () {
    expect(lines(PlanCode.enterprise), [
      (PlanFeatureType.lettersAll, 10, true),
      (PlanFeatureType.allFields, null, true),
      (PlanFeatureType.files, null, true),
      (PlanFeatureType.team, 5, true),
    ]);
  });

  test('"Tövsiyə edirik" yalnız Pro-dadır', () {
    expect([for (final code in PlanCode.values) plans[code]!.isAdvised], [false, true, false]);
  });

  test('illik qənaət: endirimsiz illik qiymətlə fərq', () {
    expect([for (final code in PlanCode.values) plans[code]!.yearlySaving], [189, 289, 589]);
  });
}
