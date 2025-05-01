import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/extensions/build_context_extensions.dart';
import 'package:ui_components/ui_components.dart';

class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.all(Spacing.normal),
        child: EmptyDataView(
          icon: const SvgIcon(SvgIcons.warning, size: 84),
          title: 'Access Needed',
          description: 'You don\'t have permission to access this resource.',
          action: FilledButton(onPressed: () => context.navigator.maybePop(), child: const Text('Back')),
        ),
      ),
    );
  }
}
