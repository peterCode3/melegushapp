import 'package:flutter/foundation.dart';

@immutable
sealed class ShipmentCompanyEvent {
  const ShipmentCompanyEvent();
}

class ShipmentCompanyFetch extends ShipmentCompanyEvent {
  const ShipmentCompanyFetch();
}

class ShipmentCompanyNextPage extends ShipmentCompanyEvent {
  const ShipmentCompanyNextPage();
}

class ShipmentCompanyPreviousPage extends ShipmentCompanyEvent {
  const ShipmentCompanyPreviousPage();
}

class ShipmentCompanyPageChanged extends ShipmentCompanyEvent {
  const ShipmentCompanyPageChanged({required this.page});

  final int page;
}

class ShipmentCompanySearchQueryChanged extends ShipmentCompanyEvent {
  const ShipmentCompanySearchQueryChanged({required this.query});

  final String query;
}

class ShipmentCompanyRefresh extends ShipmentCompanyEvent {
  const ShipmentCompanyRefresh();
}

class ShipmentCompanyDelete extends ShipmentCompanyEvent {
  const ShipmentCompanyDelete(this.id);

  final int id;
}
