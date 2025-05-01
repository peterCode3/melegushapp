import 'package:flutter/foundation.dart';

@immutable
sealed class LogisticDeliveryStatusEvent {
  const LogisticDeliveryStatusEvent();
}

class LogisticDeliveryStatusFetch extends LogisticDeliveryStatusEvent {
  const LogisticDeliveryStatusFetch();
}

class LogisticsDeliveryStatusNextPage extends LogisticDeliveryStatusEvent {
  const LogisticsDeliveryStatusNextPage();
}

class LogisticsDeliveryStatusPreviousPage extends LogisticDeliveryStatusEvent {
  const LogisticsDeliveryStatusPreviousPage();
}

class LogisticsDeliveryStatusPageChanged extends LogisticDeliveryStatusEvent {
  const LogisticsDeliveryStatusPageChanged({required this.page});

  final int page;
}

class LogisticDeliveryStatusSearchQueryChanged extends LogisticDeliveryStatusEvent {
  const LogisticDeliveryStatusSearchQueryChanged({required this.query});

  final String query;
}

class LogisticDeliveryStatusRefresh extends LogisticDeliveryStatusEvent {
  const LogisticDeliveryStatusRefresh();
}

class LogisticDeliveryStatusDeleted extends LogisticDeliveryStatusEvent {
  const LogisticDeliveryStatusDeleted(this.id);

  final int id;
}
