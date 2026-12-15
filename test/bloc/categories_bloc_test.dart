import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tender/core/bloc/status.dart';
import 'package:tender/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:tender/features/tenders/domain/entities/tender_category.dart';

import '../helpers/fakes.dart';

void main() {
  late FakeCategoryRepository categories;
  late FakeSubscriptionRepository subscriptions;

  setUp(() {
    categories = FakeCategoryRepository(watched: {CategoryCode.construction, CategoryCode.it});
    subscriptions = FakeSubscriptionRepository(current: FakeSubscriptionRepository.proSubscription());
  });

  blocTest<CategoriesBloc, CategoriesState>(
    'Pro paketdə 3-cü kateqoriya əlavə olunur, 4-cü limitə dəyir',
    build: () => CategoriesBloc(categories, subscriptions),
    act: (b) async {
      b.add(const CategoriesStarted());
      await Future<void>.delayed(Duration.zero);
      b
        ..add(const CategoryToggled(CategoryCode.medical))
        ..add(const CategoryToggled(CategoryCode.transport));
    },
    verify: (b) {
      expect(b.state.status, LoadStatus.success);
      expect(b.state.limit, 3);
      expect(b.state.selected, {CategoryCode.construction, CategoryCode.it, CategoryCode.medical});
      expect(b.state.message?.value, CategoriesMessage.limitReached);
    },
  );

  blocTest<CategoriesBloc, CategoriesState>(
    'yadda saxlama repository-yə ötürülür',
    build: () => CategoriesBloc(categories, subscriptions),
    act: (b) async {
      b.add(const CategoriesStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const CategoryToggled(CategoryCode.it));
      await Future<void>.delayed(Duration.zero);
      expect(b.state.hasChanges, isTrue);
      b.add(const CategoriesSaved());
    },
    verify: (b) {
      expect(categories.saved, {CategoryCode.construction});
      expect(b.state.hasChanges, isFalse);
      expect(b.state.message?.value, CategoriesMessage.saved);
    },
  );

  blocTest<CategoriesBloc, CategoriesState>(
    'limit serverin verdiyi qədərdir',
    build: () {
      subscriptions.current = null;
      categories
        ..watched = {}
        ..limit = 1;
      return CategoriesBloc(categories, subscriptions);
    },
    act: (b) async {
      b.add(const CategoriesStarted());
      await Future<void>.delayed(Duration.zero);
      b
        ..add(const CategoryToggled(CategoryCode.it))
        ..add(const CategoryToggled(CategoryCode.energy));
    },
    verify: (b) {
      expect(b.state.limit, 1);
      expect(b.state.isUnlimited, isFalse);
      expect(b.state.selected, {CategoryCode.it});
    },
  );
}
