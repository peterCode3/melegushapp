import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:ui_components/ui_components.dart';

class FilterActionsBar extends StatelessWidget {
  const FilterActionsBar({
    super.key,
    required this.hasFilterApplied,
    required this.onCancel,
    required this.onClearFilters,
    required this.onApply,
  });

  final bool hasFilterApplied;
  final VoidCallback onCancel;
  final VoidCallback onClearFilters;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Material(
      color: context.colorScheme.surfaceContainer,
      child: BottomPersistenceBar(
        maintainBottomViewPadding: false,
        spacing: Spacing.normal,
        direction: Axis.horizontal,
        children: [
          if (hasFilterApplied)
            Expanded(
              child: ElevatedButton(
                style: ElevatedButtonNeutralStyle(context),
                onPressed: onClearFilters,
                child: Text(localizations.clearFilterButtonLabel),
              ),
            )
          else
            Expanded(
              child: ElevatedButton(
                style: ElevatedButtonNeutralStyle(context),
                onPressed: onCancel,
                child: Text(localizations.cancelButtonLabel),
              ),
            ),
          Expanded(
            child: ElevatedButton(
              style: ElevatedButtonPrimaryStyle(context),
              onPressed: onApply,
              child: Text(localizations.applyButtonLabel),
            ),
          ),
        ],
      ),
    );
  }
}
