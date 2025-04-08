import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'logic/shipment_company_bloc.dart';
import 'logic/shipment_company_event.dart';

class ShipmentCompaniesShellBuilder extends StatelessWidget {
  const ShipmentCompaniesShellBuilder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ShipmentCompanyBloc(shipmentRepository: RepositoryProvider.of(context))
          ..add(const ShipmentCompanyFetch());
      },
      child: child,
    );
  }
}
