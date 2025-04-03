import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class LogoutSheet extends StatelessWidget {
  const LogoutSheet({super.key});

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
                  spacing: Spacing.xSmall,
                  children: [
                    Text('Are you sure you want to log out?', style: textTheme.titleMedium),
                    Text(
                      'You will need to log in again to access your account.',
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),
          BottomPersistenceBar(
            constraints: LayoutConstraints.compat,
            spacing: Spacing.normal,
            direction: Axis.horizontal,
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButtonNeutralStyle(context),
                  onPressed: () => context.navigator.pop(false),
                  child: const Text('Cancel'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  style: FilledButtonErrorStyle(context),
                  onPressed: () => context.navigator.pop(true),
                  child: const Text('Logout'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
