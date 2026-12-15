import 'package:equatable/equatable.dart';

class PagedResult<T> extends Equatable {
  const PagedResult({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  final List<T> items;
  final int total;
  final int page;
  final int pageSize;

  bool get hasMore => page * pageSize < total;

  PagedResult<R> map<R>(R Function(T item) convert) => PagedResult<R>(
        items: items.map(convert).toList(growable: false),
        total: total,
        page: page,
        pageSize: pageSize,
      );

  @override
  List<Object?> get props => [items, total, page, pageSize];
}
