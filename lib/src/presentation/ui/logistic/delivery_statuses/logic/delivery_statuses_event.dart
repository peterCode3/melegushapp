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
