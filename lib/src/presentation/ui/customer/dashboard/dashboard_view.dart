import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/customer_navigation.dart';
import 'package:melegush/src/presentation/logic/dashboard.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/customer_dashboard_cubit.dart';

part 'widgets/quick_menus.dart';
part 'widgets/statistics.dart';

class CustomerDashboardView extends StatelessWidget {
  const CustomerDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            return DashboardCubit(dashboardRepository: RepositoryProvider.of(context))..fetchData();
          },
        ),
        BlocProvider(
          create: (context) {
            return CustomerDashboardCubit(logisticRepository: RepositoryProvider.of(context))..fetchData();
          },
        ),
      ],
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatefulWidget {
  const _DashboardView();

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppToolbar(
        leadingSpacing: Spacing.normal,
        titleSpacing: Spacing.normal,
        centerTitle: false,
        leading: UserAvatarView(
          onPressed: () {
            context.read<CustomerNavigationBloc>().add(
              const CustomerNavigationDestinationChanged(CustomerNavDestination.profile),
            );
          },
        ),
        title: Builder(
          builder: (context) {
            final ThemeData(:colorScheme, :textTheme) = context.theme;
            final localizations = context.localizations;

            final now = DateTime.now();
            final String greetings = switch (now.hour) {
              >= 6 && < 12 => localizations.morningGreeting,
              >= 12 && < 17 => localizations.afternoonGreeting,
              >= 17 => localizations.eveningGreeting,
              _ => localizations.nightGreeting,
            };

            final fullName = context.select<UserProfileBloc, String?>((bloc) => bloc.state.data?.fullName);

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.xSmall,
              children: [
                Text(
                  '${localizations.helloGreeting} ${fullName ?? ""}',
                  style: TextStyle(color: colorScheme.onPrimary),
                ),
                Text(greetings, style: textTheme.bodySmall?.copyWith(color: colorScheme.onPrimary.withAlpha(180))),
              ],
            );
          },
        ),
      ),
      body: Builder(
        builder: (context) {
          return Stack(
            fit: StackFit.expand,
            children: [
              const Positioned(top: 0, left: 0, right: 0, child: HeaderDecoration(key: Key('dashboard_header'))),
              Positioned.fill(
                top: context.mediaQueryPadding.top,
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: const _DashboardContentView(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DashboardContentView extends StatelessWidget {
  const _DashboardContentView();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () {
        return Future.wait([
          context.read<DashboardCubit>().fetchData(),
          context.read<CustomerDashboardCubit>().fetchData(),
        ]);
      },
      child: CustomScrollView(
        slivers: [
          const SliverGap(Spacing.normal),
          const SliverSafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: Spacing.normal),
            sliver: SliverToBoxAdapter(child: _QuickMenuCard()),
          ),
          /*const SliverGap(Spacing.normal),
          const SliverSafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.symmetric(horizontal: Spacing.normal),
            sliver: SliverToBoxAdapter(child: _StatisticsCard()),
          ),*/
          SliverGap(Spacing.normal + context.mediaQueryPadding.bottom),
        ],
      ),
    );
  }
}
