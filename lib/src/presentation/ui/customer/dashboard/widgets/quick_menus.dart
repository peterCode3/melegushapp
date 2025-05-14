part of '../dashboard_view.dart';

class _QuickMenuCard extends StatelessWidget {
  const _QuickMenuCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: Shapes.medium,
      elevation: 4,
      child: Column(
        children: [
          const ListTile(title: Text('Quick Menus')),
          GridView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 120,
              crossAxisSpacing: Spacing.medium,
              mainAxisSpacing: Spacing.medium,
              mainAxisExtent: 132,
            ),
            children: [
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>((value) => value.state.vehicles);
                  return _QuickMenuTile(
                    icon: SvgIcons.vehicleCount,
                    label: 'Vehicles',
                    count: count,
                    onPressed: () {
                      context.read<CustomerNavigationBloc>().add(
                        const CustomerNavigationDestinationChanged(CustomerNavDestination.vehicles),
                      );
                    },
                  );
                },
              ),

              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.initial?.count ?? 0,
                  );
                  return _QuickMenuTile(icon: SvgIcons.vehicleCount, label: 'Initial', count: count);
                },
              ),

              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.onHand?.count ?? 0,
                  );
                  return _QuickMenuTile(icon: SvgIcons.vehicleCount, label: 'On Hand', count: count);
                },
              ),

              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.manifest?.count ?? 0,
                  );
                  return _QuickMenuTile(icon: SvgIcons.vehicleCount, label: 'Manifest', count: count);
                },
              ),

              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.pickedUp?.count ?? 0,
                  );
                  return _QuickMenuTile(icon: SvgIcons.vehiclePickedUp, label: 'Picked Up', count: count);
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.onTheWay?.count ?? 0,
                  );

                  return _QuickMenuTile(icon: SvgIcons.vehicleCount, label: 'On The Way', count: count);
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.shipped?.count ?? 0,
                  );

                  return _QuickMenuTile(icon: SvgIcons.vehicleCount, label: 'Shipped', count: count);
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.arrived?.count ?? 0,
                  );

                  return _QuickMenuTile(icon: SvgIcons.vehicleCount, label: 'Arrived', count: count);
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.handedOver?.count ?? 0,
                  );

                  return _QuickMenuTile(icon: SvgIcons.vehicleCount, label: 'handed Over', count: count);
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>((value) => value.state.tasks);
                  return _QuickMenuTile(
                    icon: SvgIcons.task,
                    label: 'Tasks',
                    count: count,
                    onPressed: () => context.push('/customer/tasks'),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickMenuTile extends StatelessWidget {
  const _QuickMenuTile({required this.icon, required this.label, required this.count, this.onPressed});

  final String icon;
  final String label;
  final int count;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Card(
      color: colorScheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Column(
          spacing: Spacing.small,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Material(
              shape: CircleBorder(side: BorderSide(color: colorScheme.primaryContainer, width: 1.5)),
              child: Container(
                margin: const EdgeInsets.all(Spacing.xSmall),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [colorScheme.primary.withValues(alpha: 0.08), colorScheme.primary.withValues(alpha: 0.3)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
                padding: const EdgeInsets.all(Spacing.small),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: colorScheme.surfaceContainerLowest,
                  child: SvgIcon(icon, color: colorScheme.onPrimaryContainer, size: 20),
                ),
              ),
            ),
            Column(
              spacing: Spacing.xSmall,
              children: [
                Text(label, style: textTheme.labelMedium),
                Material(
                  color: colorScheme.primaryContainer,
                  shape: const StadiumBorder(),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 64),
                    padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.xSmall),
                    child: Text(
                      count.toString(),
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontFeatures: [const FontFeature.tabularFigures()],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
