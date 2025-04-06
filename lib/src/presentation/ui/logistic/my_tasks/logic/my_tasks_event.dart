import 'package:flutter/foundation.dart';

@immutable
sealed class LogisticMyVehicleTasksEvent {
  const LogisticMyVehicleTasksEvent();
}

class LogisticMyVehicleTasksFetch extends LogisticMyVehicleTasksEvent {
  const LogisticMyVehicleTasksFetch();
}

class LogisticsMyVehicleTasksNextPage extends LogisticMyVehicleTasksEvent {
  const LogisticsMyVehicleTasksNextPage();
}

class LogisticsMyVehicleTasksPreviousPage extends LogisticMyVehicleTasksEvent {
  const LogisticsMyVehicleTasksPreviousPage();
}

class LogisticsMyVehicleTasksPageChanged extends LogisticMyVehicleTasksEvent {
  const LogisticsMyVehicleTasksPageChanged({required this.page});

  final int page;
}

class LogisticMyVehicleTasksSearchQueryChanged extends LogisticMyVehicleTasksEvent {
  const LogisticMyVehicleTasksSearchQueryChanged({required this.query});

  final String query;
}

class LogisticMyVehicleTasksRefresh extends LogisticMyVehicleTasksEvent {
  const LogisticMyVehicleTasksRefresh();
}
