import 'package:flutter/foundation.dart';

@immutable
sealed class PaginationListEvent {
  const PaginationListEvent();
}

class PaginationListFetch extends PaginationListEvent {
  const PaginationListFetch();
}

class PaginationListRefresh extends PaginationListEvent {
  const PaginationListRefresh();
}

class PaginationListLoadMore extends PaginationListEvent {
  const PaginationListLoadMore();
}

class PaginationListSearchQueryChanged extends PaginationListEvent {
  const PaginationListSearchQueryChanged({required this.query});

  final String query;
}
