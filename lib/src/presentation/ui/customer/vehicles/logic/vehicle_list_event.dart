import 'package:flutter/foundation.dart';

import 'vehicle_list_state.dart';

@immutable
class LogisticVehicleListEvent {
  const LogisticVehicleListEvent();
}

class LogisticVehicleListFetch extends LogisticVehicleListEvent {
  const LogisticVehicleListFetch();
}

class LogisticVehicleListFetchFilter extends LogisticVehicleListEvent {
  const LogisticVehicleListFetchFilter();
}

class LogisticVehicleListRefresh extends LogisticVehicleListEvent {
  const LogisticVehicleListRefresh();
}

class LogisticVehicleListLoadMore extends LogisticVehicleListEvent {
  const LogisticVehicleListLoadMore();
}

class LogisticVehicleListSearchQueryChanged extends LogisticVehicleListEvent {
  const LogisticVehicleListSearchQueryChanged({required this.query});

  final String query;
}

class LogisticVehicleListFilterChanged extends LogisticVehicleListEvent {
  const LogisticVehicleListFilterChanged({required this.filter});

  final CustomerLogisticVehiclesFilter filter;
}
