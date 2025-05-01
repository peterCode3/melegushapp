import 'package:flutter/foundation.dart';

import 'vehicles_state.dart';

@immutable
sealed class LogisticVehiclesEvent {
  const LogisticVehiclesEvent();
}

class LogisticVehiclesFetch extends LogisticVehiclesEvent {
  const LogisticVehiclesFetch();
}

class LogisticVehiclesFetchFilter extends LogisticVehiclesEvent {
  const LogisticVehiclesFetchFilter();
}

class LogisticVehiclesNextPage extends LogisticVehiclesEvent {
  const LogisticVehiclesNextPage();
}

class LogisticVehiclesPreviousPage extends LogisticVehiclesEvent {
  const LogisticVehiclesPreviousPage();
}

class LogisticVehiclesPageChanged extends LogisticVehiclesEvent {
  const LogisticVehiclesPageChanged({required this.page});

  final int page;
}

class LogisticVehicleSearchQueryChanged extends LogisticVehiclesEvent {
  const LogisticVehicleSearchQueryChanged({required this.query});

  final String query;
}

class LogisticVehiclesRefresh extends LogisticVehiclesEvent {
  const LogisticVehiclesRefresh();
}

class LogisticVehicleDeleted extends LogisticVehiclesEvent {
  const LogisticVehicleDeleted(this.id);

  final int id;
}

class LogisticVehiclesFilterChanged extends LogisticVehiclesEvent {
  const LogisticVehiclesFilterChanged({required this.filter});

  final LogisticVehiclesFilter filter;
}
