import 'package:flutter/foundation.dart';

@immutable
sealed class LogisticTasksEvent {
  const LogisticTasksEvent();
}

class LogisticTasksFetch extends LogisticTasksEvent {
  const LogisticTasksFetch();
}

class LogisticsTasksNextPage extends LogisticTasksEvent {
  const LogisticsTasksNextPage();
}

class LogisticsTasksPreviousPage extends LogisticTasksEvent {
  const LogisticsTasksPreviousPage();
}

class LogisticsTasksPageChanged extends LogisticTasksEvent {
  const LogisticsTasksPageChanged({required this.page});

  final int page;
}

class LogisticTasksSearchQueryChanged extends LogisticTasksEvent {
  const LogisticTasksSearchQueryChanged({required this.query});

  final String query;
}

class LogisticTasksRefresh extends LogisticTasksEvent {
  const LogisticTasksRefresh();
}
