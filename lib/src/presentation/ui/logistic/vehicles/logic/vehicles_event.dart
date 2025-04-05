import 'package:flutter/foundation.dart';

@immutable
sealed class LogisticsVehiclesEvent {
  const LogisticsVehiclesEvent();
}

class LogisticVehiclesFetch extends LogisticsVehiclesEvent {
  const LogisticVehiclesFetch();
}

class LogisticsVehiclesNextPage extends LogisticsVehiclesEvent {
  const LogisticsVehiclesNextPage();
}

class LogisticsVehiclesPreviousPage extends LogisticsVehiclesEvent {
  const LogisticsVehiclesPreviousPage();
}

class LogisticsVehiclesPageChanged extends LogisticsVehiclesEvent {
  const LogisticsVehiclesPageChanged({required this.page});

  final int page;
}
