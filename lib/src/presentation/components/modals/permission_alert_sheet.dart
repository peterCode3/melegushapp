import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../components.dart';

class _PermissionAlertContent extends StatelessWidget {
  const _PermissionAlertContent({required this.title, required this.content, required this.onOpenSettings});

  final Widget title;
  final Widget content;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return DefaultTextStyle.merge(
      textAlign: TextAlign.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(Spacing.medium),
            child: Column(
              spacing: Spacing.large,
              children: [
                const SvgIcon(SvgIcons.warning, size: 48),
                Column(
                  spacing: Spacing.small,
                  children: [
                    DefaultTextStyle.merge(style: textTheme.titleMedium, child: title),
                    DefaultTextStyle.merge(style: TextStyle(color: colorScheme.onSurfaceVariant), child: content),
                  ],
                ),
              ],
            ),
          ),
          BottomPersistenceBar(
            constraints: LayoutConstraints.compat,
            spacing: Spacing.medium,
            direction: Axis.horizontal,
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButtonNeutralStyle(context),
                  onPressed: () => context.navigator.pop(false),
                  child: const Text('Cancel'),
                ),
              ),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: onOpenSettings,
                  child: const Text('Open Settings'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

void showPermissionAlert({
  required BuildContext context,
  required String title,
  required String content,
  required VoidCallback onOpenSettings,
}) {
  showCommonBottomSheet<void>(
    context: context,
    isScrollControlled: false,
    builder: (context) {
      return _PermissionAlertContent(
        title: Text(title),
        content: Text(content),
        onOpenSettings: () {
          onOpenSettings();
          context.navigator.pop();
        },
      );
    },
  );
}
