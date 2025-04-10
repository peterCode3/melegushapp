import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/resources/constraints.dart';
import 'package:melegush/src/utils/utils.dart';

class EmptyDataView extends StatelessWidget {
  const EmptyDataView({super.key, this.icon, required this.title, this.description, this.action});

  final Widget? icon;
  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Center(
      child: ConstrainedBox(
        constraints: LayoutConstraints.emptyView,
        child: Column(
          spacing: Spacing.xLarge,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 320, maxHeight: 320),
                  child: Center(heightFactor: 1.0, widthFactor: 1.0, child: icon),
                ),
              ),
            Column(
              spacing: Spacing.small,
              children: [
                DefaultTextStyle.merge(style: textTheme.titleLarge, textAlign: TextAlign.center, child: Text(title)),
                if (!description.isNullOrEmpty) ...[
                  Text(
                    description ?? '',
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}
