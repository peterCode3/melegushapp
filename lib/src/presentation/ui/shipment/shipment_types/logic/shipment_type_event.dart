import 'package:flutter/foundation.dart';

@immutable
sealed class ShipmentTypeEvent {
  const ShipmentTypeEvent();
}

class ShipmentTypeFetch extends ShipmentTypeEvent {
  const ShipmentTypeFetch();
}

class ShipmentTypeNextPage extends ShipmentTypeEvent {
  const ShipmentTypeNextPage();
}

class ShipmentTypePreviousPage extends ShipmentTypeEvent {
  const ShipmentTypePreviousPage();
}

class ShipmentTypePageChanged extends ShipmentTypeEvent {
  const ShipmentTypePageChanged({required this.page});

  final int page;
}

class ShipmentTypeSearchQueryChanged extends ShipmentTypeEvent {
  const ShipmentTypeSearchQueryChanged({required this.query});

  final String query;
}

class ShipmentTypeRefresh extends ShipmentTypeEvent {
  const ShipmentTypeRefresh();
}

class ShipmentTypeDelete extends ShipmentTypeEvent {
  const ShipmentTypeDelete(this.id);

  final int id;
}
