import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/dashboard_bloc.dart';
import 'logic/dashboard_event.dart';
import 'widgets/customer_finance.dart';
import 'widgets/statistics_by_customers.dart';
import 'widgets/statistics_by_destinations.dart';
import 'widgets/statistics_by_status.dart';
import 'widgets/status_count.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return DashboardBloc(dashboardRepository: RepositoryProvider.of(context))..add(const DashboardFetch());
      },
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(appBar: AppToolbar(leading: MainDrawerButton()), body: _DashboardContentView());
  }
}

class _DashboardContentView extends StatelessWidget {
  const _DashboardContentView();

  @override
  Widget build(BuildContext context) {
    final margin = AdaptiveLayout.marginOf(context);
    final spacing = AdaptiveLayout.spacingOf(context);

    final data = context.select<DashboardBloc, DashboardData?>((bloc) => bloc.state.data);
    if (data == null) {
      bool loading = context.select<DashboardBloc, bool>((bloc) => bloc.state.loading);
      if (loading) {
        return const Center(child: LoadingIndicator());
      }
      return const SizedBox.shrink();
    }

    return RefreshIndicator(
      onRefresh: () {
        context.read<DashboardBloc>().add(const DashboardFetch());
        return Future.value();
      },
      child: CustomScrollView(
        slivers: [
          SliverSafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.fromLTRB(margin, spacing, margin, spacing),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                childAspectRatio: 1.5,
                mainAxisSpacing: spacing,
                crossAxisSpacing: spacing,
              ),
              delegate: SliverChildListDelegate([
                DashboardCard(count: data.totalVehicles, label: 'Total vehicles', unit: 'pcs.'),
                DashboardCard(count: data.totalCustomers, label: 'Total customers', unit: 'pcs.'),
                DashboardCard(count: data.totalShipments, label: 'Total shipments', unit: 'pcs.'),
              ]),
            ),
          ),
          SliverSafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: margin),
            sliver: SliverToBoxAdapter(
              child: Column(
                spacing: spacing,
                children: [
                  StatisticsByStatusView(data: data.statusesWithVehicleCount),
                  CustomerFinanceView(data: data.userFinances, currency: data.primaryCurrency),
                  StatisticsByDestinationsView(data: data.vehiclesByDestination),
                  StatisticsByCustomersView(data: data.usersByVehiclesCount),
                ],
              ),
            ),
          ),
          SliverGap(context.mediaQueryPadding.bottom + spacing),
        ],
      ),
    );
  }
}
