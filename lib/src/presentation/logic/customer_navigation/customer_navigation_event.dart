import 'package:flutter/foundation.dart';

import 'customer_navigation_state.dart';

@immutable
sealed class CustomerNavigationEvent {
  const CustomerNavigationEvent();
}

class CustomerNavigationDestinationChanged extends CustomerNavigationEvent {
  const CustomerNavigationDestinationChanged(this.destination);

  final CustomerNavDestination destination;
}
