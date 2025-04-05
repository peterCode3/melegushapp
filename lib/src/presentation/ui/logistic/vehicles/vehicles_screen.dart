import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';

import 'logic/vehicles_bloc.dart';
import 'logic/vehicles_event.dart';

class LogisticVehiclesScreen extends StatelessWidget {
  const LogisticVehiclesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return LogisticsVehiclesBloc(logisticRepository: RepositoryProvider.of(context))
          ..add(const LogisticVehiclesFetch());
      },
      child: const _LogisticVehiclesView(),
    );
  }
}

class _LogisticVehiclesView extends StatelessWidget {
  const _LogisticVehiclesView();

  @override
  Widget build(BuildContext context) {
    final hasMetadata = context.select<LogisticsVehiclesBloc, bool>((bloc) => bloc.state.metadata.totalPages > 0);

    return Scaffold(
      appBar: const AppToolbar(leading: MainDrawerButton()),
      body: const _LogisticVehiclesContentView(),
      bottomNavigationBar: hasMetadata ? const _BottomBar() : null,
    );
  }
}

class _LogisticVehiclesContentView extends StatelessWidget {
  const _LogisticVehiclesContentView();

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final metadata = context.select<LogisticsVehiclesBloc, PageMetadata>((bloc) => bloc.state.metadata);

    return const Placeholder();
  }
}
