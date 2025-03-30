import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class BackIconButton extends StatelessWidget {
  const BackIconButton({super.key, this.onPressed, this.color});

  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      color: color,
      padding: const EdgeInsets.all(Spacing.medium),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed ?? () => context.navigator.maybePop(),
      icon: const SvgIcon(SvgIcons.arrowLeft),
    );
  }
}

class MenuIconButton extends StatelessWidget {
  const MenuIconButton({super.key, required this.onPressed, this.color});

  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      color: color,
      padding: const EdgeInsets.all(Spacing.medium),
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      onPressed: onPressed,
      icon: const SvgIcon(SvgIcons.menu),
    );
  }
}
