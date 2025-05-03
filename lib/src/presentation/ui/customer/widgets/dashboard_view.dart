import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';

import '../../main/dashboard/logic/dashboard_bloc.dart';
import '../../main/dashboard/logic/dashboard_event.dart';
import 'profile_menu.dart';

class CustomerDashboardView extends StatelessWidget {
  const CustomerDashboardView({super.key});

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
    return const Scaffold(
      appBar: AppToolbar(title: Text('Dashboard'), actions: [ProfileMenuButton()]),
      body: _DashboardContentView(),
    );
  }
}

class _DashboardContentView extends StatelessWidget {
  const _DashboardContentView();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () {
        context.read<DashboardBloc>().add(const DashboardFetch());
        return Future.value();
      },
      child: DashboardContentView(
        data: context.select<DashboardBloc, DashboardData?>((bloc) => bloc.state.data),
        loading: context.select<DashboardBloc, bool>((bloc) => bloc.state.loading),
      ),
    );
  }
}
