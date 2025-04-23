import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class DeleteSheet extends StatelessWidget {
  const DeleteSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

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
                    Text(localizations.deleteConfirmationTitle, style: textTheme.titleMedium),
                    Text(
                      localizations.deleteConfirmationDescription,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ],
            ),
          ),
          BottomPersistenceBar(
            spacing: Spacing.normal,
            direction: Axis.horizontal,
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButtonNeutralStyle(context),
                  onPressed: () => context.navigator.pop(false),
                  child: Text(localizations.cancelButtonLabel),
                ),
              ),
              Expanded(
                child: FilledButton(
                  style: FilledButtonErrorStyle(context),
                  onPressed: () => context.navigator.pop(true),
                  child: Text(localizations.deleteButtonLabel),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
