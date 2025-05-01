import 'package:flutter/foundation.dart';

@immutable
sealed class DashboardEvent {
  const DashboardEvent();
}

class DashboardFetch extends DashboardEvent {
  const DashboardFetch();
}
