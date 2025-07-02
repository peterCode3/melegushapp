part of '../dashboard_view.dart';

class _QuickMenuCard extends StatelessWidget {
  const _QuickMenuCard();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Card(
      shape: Shapes.medium,
      elevation: 4,
      child: Column(
        children: [
          ListTile(title: Text(localizations.quickMenusTitle)),
          GridView(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.none, Spacing.normal, Spacing.normal),
            shrinkWrap: true,
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 120,
              crossAxisSpacing: Spacing.medium,
              mainAxisSpacing: Spacing.medium,
              mainAxisExtent: math.max(140.0, context.textScaler.scale(28 * 1.5) + 108),
            ),
            children: [
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>((value) => value.state.vehicles);
                  return _QuickMenuTile(
                    icon: SvgIcons.vehicleCount,
                    label: localizations.vehiclesLabel,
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
                    (value) => value.state.vehicleStatusCount.onHand?.count ?? 0,
                  );
                  return _QuickMenuTile(
                    icon: SvgIcons.vehicleCount,
                    label: localizations.onHandLabel,
                    count: count,
                    onPressed: () => context.push('/customer/vehicle/on_hand'),
                  );
                },
              ),

              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.manifest?.count ?? 0,
                  );
                  return _QuickMenuTile(
                    icon: SvgIcons.vehicleCount,
                    label: localizations.manifestLabel,
                    count: count,
                    onPressed: () => context.push('/customer/vehicle/manifest'),
                  );
                },
              ),

              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.pickedUp?.count ?? 0,
                  );
                  return _QuickMenuTile(
                    icon: SvgIcons.vehiclePickedUp,
                    label: localizations.pickedUpLabel,
                    count: count,
                    onPressed: () => context.push('/customer/vehicle/picked_up'),
                  );
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.onTheWay?.count ?? 0,
                  );

                  return _QuickMenuTile(
                    icon: SvgIcons.vehicleCount,
                    label: localizations.onTheWayLabel,
                    count: count,
                    onPressed: () => context.push('/customer/vehicle/on_the_way'),
                  );
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.shipped?.count ?? 0,
                  );

                  return _QuickMenuTile(
                    icon: SvgIcons.vehicleCount,
                    label: localizations.shippedLabel,
                    count: count,
                    onPressed: () => context.push('/customer/vehicle/shipped'),
                  );
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.arrived?.count ?? 0,
                  );

                  return _QuickMenuTile(
                    icon: SvgIcons.vehicleCount,
                    label: localizations.arrivedLabel,
                    count: count,
                    onPressed: () => context.push('/customer/vehicle/arrived'),
                  );
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.vehicleStatusCount.handedOver?.count ?? 0,
                  );

                  return _QuickMenuTile(
                    icon: SvgIcons.vehicleCount,
                    label: localizations.handedOverLabel,
                    count: count,
                    onPressed: () => context.push('/customer/vehicle/handed_over'),
                  );
                },
              ),
              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>((value) => value.state.tasks);
                  return _QuickMenuTile(
                    icon: SvgIcons.task,
                    label: localizations.tasksLabel,
                    count: count,
                    onPressed: () => context.push('/customer/tasks'),
                  );
                },
              ),

              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.invoicesStatusCounts.paid,
                  );
                  return _QuickMenuTile(
                    icon: SvgIcons.task,
                    label: localizations.paidInvoicesLabel,
                    count: count,
                    onPressed: () => context.go('/customer/finance/invoices/paid'),
                  );
                },
              ),

              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.invoicesStatusCounts.partiallyPaid,
                  );
                  return _QuickMenuTile(
                    icon: SvgIcons.task,
                    label: localizations.partiallyPaidInvoicesLabel,
                    count: count,
                    onPressed: () => context.go('/customer/finance/invoices/partially-paid'),
                  );
                },
              ),

              Builder(
                builder: (context) {
                  final int count = context.select<CustomerDashboardCubit, int>(
                    (value) => value.state.invoicesStatusCounts.unpaid,
                  );
                  return _QuickMenuTile(
                    icon: SvgIcons.task,
                    label: localizations.unpaidInvoicesLabel,
                    count: count,
                    onPressed: () => context.go('/customer/finance/invoices/unpaid'),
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
        child: Padding(
          padding: const EdgeInsets.all(Spacing.small),
          child: Column(
            spacing: Spacing.small,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Material(
                    shape: CircleBorder(side: BorderSide(color: colorScheme.primaryContainer, width: 1.5)),
                    child: Container(
                      margin: const EdgeInsets.all(Spacing.xSmall),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            colorScheme.primary.withValues(alpha: 0.08),
                            colorScheme.primary.withValues(alpha: 0.3),
                          ],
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
                ),
              ),
              Column(
                spacing: Spacing.small,
                children: [
                  Center(
                    child: Text(
                      label,
                      style: textTheme.labelMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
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
      ),
    );
  }
}
