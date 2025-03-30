import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

class LogoutModal extends StatelessWidget {
  const LogoutModal({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return CustomAlertDialog(
      title: localizations.logoutModalTitle,
      description: localizations.logoutDescription,
      action: Row(
        spacing: Spacing.medium,
        children: [
          Flexible(
            child: FilledButton(
              style: FilledButtonNeutralStyle(context),
              onPressed: () => context.navigator.pop(false),
              child: Text(localizations.cancelButtonLabel),
            ),
          ),
          Flexible(
            child: FilledButton(
              style: FilledButtonErrorStyle(context),
              onPressed: () => context.navigator.pop(true),
              child: Text(localizations.logoutButtonLabel),
            ),
          ),
        ],
      ),
    );
  }
}
