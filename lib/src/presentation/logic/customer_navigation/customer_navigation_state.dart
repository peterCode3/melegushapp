import 'package:equatable/equatable.dart';

enum CustomerNavDestination { dashboard, logistics, shipments, finance, users }

class CustomerNavigationState extends Equatable {
  final CustomerNavDestination destination;

  const CustomerNavigationState({required this.destination});

  @override
  List<Object?> get props => [destination];
}
