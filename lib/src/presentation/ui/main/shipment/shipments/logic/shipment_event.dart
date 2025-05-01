import 'package:flutter/foundation.dart';

@immutable
sealed class ShipmentsEvent {
  const ShipmentsEvent();
}

class ShipmentFetch extends ShipmentsEvent {
  const ShipmentFetch();
}

class ShipmentNextPage extends ShipmentsEvent {
  const ShipmentNextPage();
}

class ShipmentPreviousPage extends ShipmentsEvent {
  const ShipmentPreviousPage();
}

class ShipmentPageChanged extends ShipmentsEvent {
  const ShipmentPageChanged({required this.page});

  final int page;
}

class ShipmentSearchQueryChanged extends ShipmentsEvent {
  const ShipmentSearchQueryChanged({required this.query});

  final String query;
}

class ShipmentRefresh extends ShipmentsEvent {
  const ShipmentRefresh();
}

class ShipmentDeleted extends ShipmentsEvent {
  const ShipmentDeleted(this.id);

  final int id;
}
