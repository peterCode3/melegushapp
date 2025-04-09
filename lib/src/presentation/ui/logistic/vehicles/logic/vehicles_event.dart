import 'package:flutter/foundation.dart';

@immutable
sealed class LogisticVehiclesEvent {
  const LogisticVehiclesEvent();
}

class LogisticVehiclesFetch extends LogisticVehiclesEvent {
  const LogisticVehiclesFetch();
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

class LogisticVehicleRefresh extends LogisticVehiclesEvent {
  const LogisticVehicleRefresh();
}

class LogisticVehicleDeleted extends LogisticVehiclesEvent {
  const LogisticVehicleDeleted(this.id);

  final int id;
}
