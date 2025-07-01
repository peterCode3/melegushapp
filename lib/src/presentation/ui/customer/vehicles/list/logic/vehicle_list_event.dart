import 'package:flutter/foundation.dart';

@immutable
class LogisticVehicleStatusListEvent {
  const LogisticVehicleStatusListEvent();
}

class LogisticVehicleStatusListFetch extends LogisticVehicleStatusListEvent {
  const LogisticVehicleStatusListFetch();
}

class LogisticVehicleStatusListRefresh extends LogisticVehicleStatusListEvent {
  const LogisticVehicleStatusListRefresh();
}
