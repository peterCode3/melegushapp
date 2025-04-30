import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/localization/localization.dart';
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
  const FilterIconButton({super.key, required this.onPressed, this.isActive = false});

  final VoidCallback onPressed;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return IconButton(
      style: IconButton.styleFrom(
        backgroundColor: isActive ? colorScheme.surfaceContainerLow : Colors.transparent,
        foregroundColor: isActive ? colorScheme.onPrimaryContainer : colorScheme.onSurface,
        side: BorderSide(
          color: isActive ? colorScheme.onPrimaryContainer : colorScheme.outline,
          width: isActive ? 2 : 1,
        ),
      ),
      onPressed: onPressed,
      icon: const SvgIcon(SvgIcons.filter),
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
      label: Text(label ?? context.localizations.addButtonLabel),
    );
  }
}

class AddIconButton extends StatelessWidget {
  const AddIconButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      padding: const EdgeInsets.all(Spacing.medium),
      onPressed: onPressed,
      icon: const SvgIcon(SvgIcons.add),
    );
  }
}

class ViewIconButton extends StatelessWidget {
  const ViewIconButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return IconButton(
      style: IconButton.styleFrom(
        foregroundColor: colorScheme.onPrimaryContainer,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: onPressed,
      icon: const SvgIcon(SvgIcons.eye),
    );
  }
}

class EditIconButton extends StatelessWidget {
  const EditIconButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return IconButton(
      style: IconButton.styleFrom(
        foregroundColor: colorScheme.secondary,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: onPressed,
      icon: const SvgIcon(SvgIcons.edit),
    );
  }
}

class DeleteIconButton extends StatelessWidget {
  const DeleteIconButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return IconButton(
      style: IconButton.styleFrom(foregroundColor: colorScheme.error, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
      onPressed: onPressed,
      icon: const SvgIcon(SvgIcons.delete),
    );
  }
}
