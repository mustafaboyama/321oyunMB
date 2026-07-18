import 'package:equatable/equatable.dart';

/// A page of results from a repository query, used for any list endpoint
/// that will eventually be server-paginated (leaderboards, match history,
/// friends lists, etc.).
final class Paginated<T> extends Equatable {
  const Paginated({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalCount,
  });

  const Paginated.empty({this.pageSize = 20})
    : items = const [],
      page = 0,
      totalCount = 0;

  final List<T> items;
  final int page;
  final int pageSize;
  final int totalCount;

  bool get hasMore => (page + 1) * pageSize < totalCount;
  bool get isEmpty => items.isEmpty;

  @override
  List<Object?> get props => [items, page, pageSize, totalCount];
}
