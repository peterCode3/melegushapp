import 'package:flutter_bloc/flutter_bloc.dart';

import 'customer_navigation_event.dart';
import 'customer_navigation_state.dart';

class CustomerNavigationBloc extends Bloc<CustomerNavigationEvent, CustomerNavigationState> {
  CustomerNavigationBloc() : super(const CustomerNavigationState(destination: CustomerNavDestination.dashboard)) {
    on<CustomerNavigationDestinationChanged>(_onDestinationChanged);
  }

  void _onDestinationChanged(CustomerNavigationDestinationChanged event, Emitter<CustomerNavigationState> emit) {
    emit(CustomerNavigationState(destination: event.destination));
  }
}
