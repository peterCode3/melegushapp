import 'package:flutter/foundation.dart';

@immutable
sealed class VehicleTaskTypeEvent {
  const VehicleTaskTypeEvent();
}

class VehicleTaskTypeFetch extends VehicleTaskTypeEvent {
  const VehicleTaskTypeFetch();
}

class VehicleTaskTypeNextPage extends VehicleTaskTypeEvent {
  const VehicleTaskTypeNextPage();
}

class VehicleTaskTypePreviousPage extends VehicleTaskTypeEvent {
  const VehicleTaskTypePreviousPage();
}

class VehicleTaskTypePageChanged extends VehicleTaskTypeEvent {
  const VehicleTaskTypePageChanged({required this.page});

  final int page;
}

class VehicleTaskTypeSearchQueryChanged extends VehicleTaskTypeEvent {
  const VehicleTaskTypeSearchQueryChanged({required this.query});

  final String query;
}

class VehicleTaskTypeRefresh extends VehicleTaskTypeEvent {
  const VehicleTaskTypeRefresh();
}

class VehicleTaskTypeDelete extends VehicleTaskTypeEvent {
  const VehicleTaskTypeDelete(this.id);

  final int id;
}
