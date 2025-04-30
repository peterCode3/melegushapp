import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/presentation.dart';
import 'package:melegush/src/utils/utils.dart';

import 'logic/dashboard_bloc.dart';
import 'logic/dashboard_event.dart';
import 'widgets/customer_finance.dart';
import 'widgets/delivery_statistics.dart';
import 'widgets/finance.dart';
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
    final data = context.select<DashboardBloc, DashboardData?>((bloc) => bloc.state.data);
    if (data == null) {
      bool loading = context.select<DashboardBloc, bool>((bloc) => bloc.state.loading);
      if (loading) {
        return const Center(child: LoadingIndicator());
      }
      return const SizedBox.shrink();
    }

    final localizations = context.localizations;
    final isCustomer = context.select<UserProfileBloc, bool>((bloc) => bloc.state.data?.isCustomer ?? false);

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
            minimum: const EdgeInsets.all(Spacing.medium),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisExtent: 140,
                mainAxisSpacing: Spacing.medium,
                crossAxisSpacing: Spacing.medium,
              ),
              delegate: SliverChildListDelegate([
                DashboardCard(
                  count: data.totalVehicles,
                  label: localizations.totalVehiclesLabel,
                  unit: localizations.piecesUnit,
                ),
                DashboardCard(
                  count: data.totalCustomers,
                  label: localizations.totalCustomersLabel,
                  unit: localizations.piecesUnit,
                ),
                DashboardCard(
                  count: data.totalShipments,
                  label: localizations.totalShipmentsLabel,
                  unit: localizations.piecesUnit,
                ),
              ]),
            ),
          ),
          SliverSafeArea(
            top: false,
            bottom: false,
            minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            sliver: SliverToBoxAdapter(
              child: Column(
                spacing: Spacing.medium,
                children: [
                  StatisticsByStatusView(data: data.statusesWithVehicleCount),
                  if (isCustomer) ...[
                    if (data.vehiclesByDestination.destinations.isNotEmpty)
                      MyDeliveryStatisticsView(data: data.vehiclesByDestination.destinations.first),
                    if (data.userFinances.isNotEmpty)
                      MyFinanceView(data: data.userFinances.first, currency: data.primaryCurrency),
                  ] else ...[
                    CustomerFinanceView(data: data.userFinances, currency: data.primaryCurrency),
                  ],
                  StatisticsByDestinationsView(data: data.vehiclesByDestination),
                  if (!isCustomer) StatisticsByCustomersView(data: data.usersByVehiclesCount),
                ],
              ),
            ),
          ),
          SliverGap(context.mediaQueryPadding.bottom + Spacing.medium),
        ],
      ),
    );
  }
}
