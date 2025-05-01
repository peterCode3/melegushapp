import 'package:flutter/foundation.dart';

@immutable
sealed class LogisticDestinationEvent {
  const LogisticDestinationEvent();
}

class LogisticDestinationFetch extends LogisticDestinationEvent {
  const LogisticDestinationFetch();
}

class LogisticsDestinationNextPage extends LogisticDestinationEvent {
  const LogisticsDestinationNextPage();
}

class LogisticsDestinationPreviousPage extends LogisticDestinationEvent {
  const LogisticsDestinationPreviousPage();
}

class LogisticsDestinationPageChanged extends LogisticDestinationEvent {
  const LogisticsDestinationPageChanged({required this.page});

  final int page;
}

class LogisticDestinationSearchQueryChanged extends LogisticDestinationEvent {
  const LogisticDestinationSearchQueryChanged({required this.query});

  final String query;
}

class LogisticDestinationRefresh extends LogisticDestinationEvent {
  const LogisticDestinationRefresh();
}

class LogisticDestinationDeleted extends LogisticDestinationEvent {
  const LogisticDestinationDeleted(this.id);

  final int id;
}
