import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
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

class FilterIconButton extends StatelessWidget {
  const FilterIconButton({super.key, required this.onPressed, this.color, this.isActive = false});

  final VoidCallback onPressed;
  final bool isActive;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      color: color,
      padding: const EdgeInsets.all(Spacing.medium),
      onPressed: onPressed,
      icon: Badge(
        smallSize: 10,
        isLabelVisible: isActive,
        backgroundColor: context.theme.colorScheme.onPrimaryContainer,
        child: const SvgIcon(SvgIcons.filter),
      ),
    );
  }
}

class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onPressed, this.label});

  final VoidCallback onPressed;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: colorScheme.secondary,
        foregroundColor: colorScheme.onSecondary,
        iconColor: colorScheme.onSecondary,
        minimumSize: const Size(84, 40),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
      ),
      onPressed: onPressed,
      icon: const SvgIcon(SvgIcons.add),
      label: Text(label ?? 'Add'),
    );
  }
}
