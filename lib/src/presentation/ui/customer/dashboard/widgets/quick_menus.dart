part of '../dashboard_view.dart';

class _QuickMenuCard extends StatelessWidget {
  const _QuickMenuCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: Shapes.medium,
      elevation: 4,
      child: Column(children: [ListTile(onTap: () => context.push("/customer/tasks"), title: Text("Quick Menus"))]),
    );
  }
}
