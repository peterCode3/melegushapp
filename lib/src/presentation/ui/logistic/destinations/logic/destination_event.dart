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
