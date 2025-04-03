part of '../button.dart';

class FilledButtonDefaultStyle extends ButtonStyle with _ButtonExpandedForeground {
  const FilledButtonDefaultStyle(this.colorScheme);

  final ColorScheme colorScheme;

  @override
  WidgetStateProperty<OutlinedBorder?>? get shape => const WidgetStatePropertyAll(Shapes.medium);

  @override
  WidgetStateProperty<Size?>? get minimumSize => const WidgetStatePropertyAll(LayoutConstants.minimumButtonSize);

  @override
  WidgetStateProperty<Size?>? get maximumSize => const WidgetStatePropertyAll(LayoutConstants.maximumButtonSize);

  @override
  WidgetStateProperty<EdgeInsetsGeometry?>? get padding =>
      const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: Spacing.normal, horizontal: Spacing.large));

  @override
  WidgetStateProperty<Color?>? get backgroundColor =>
      _FilledButtonColor(colorScheme.primary, colorScheme.onSurface.withValues(alpha: 0.25));

  @override
  WidgetStateProperty<Color?>? get foregroundColor =>
      _FilledButtonColor(colorScheme.onPrimary, colorScheme.onSurfaceVariant);

  @override
  WidgetStateProperty<Color?>? get iconColor =>
      _FilledButtonColor(colorScheme.onPrimary, colorScheme.onSurfaceVariant);

  @override
  WidgetStateProperty<Color?>? get overlayColor => _ButtonOverlayColor(colorScheme.onPrimary);

  @override
  bool get expanded => false;
}

@immutable
class _FilledButtonColor extends WidgetStateProperty<Color?> with Diagnosticable {
  _FilledButtonColor(this.color, [this.disabled]);

  final Color color;
  final Color? disabled;

  @override
  Color? resolve(Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) {
      return disabled;
    }
    return color;
  }
}

class FilledButtonPrimaryStyle extends ButtonStyle with _ButtonExpandedForeground {
  FilledButtonPrimaryStyle(this.context, {super.visualDensity, this.expanded = true});

  final BuildContext context;
  @override
  final bool expanded;

  late final ThemeData _theme = Theme.of(context);
  late final ColorScheme _colorScheme = _theme.colorScheme;

  @override
  WidgetStateProperty<Color?>? get backgroundColor => _FilledButtonColor(_colorScheme.primary);

  @override
  WidgetStateProperty<Color?>? get foregroundColor => _FilledButtonColor(_colorScheme.onPrimary);

  @override
  WidgetStateProperty<Color?>? get overlayColor => _ButtonOverlayColor(_colorScheme.onPrimary);

  @override
  WidgetStateProperty<Color?>? get iconColor => _FilledButtonColor(_colorScheme.onPrimary);
}

class FilledButtonSecondaryStyle extends ButtonStyle with _ButtonExpandedForeground {
  FilledButtonSecondaryStyle(this.context, {super.visualDensity, this.expanded = true});

  final BuildContext context;
  @override
  final bool expanded;

  late final ThemeData _theme = Theme.of(context);
  late final ColorScheme _colorScheme = _theme.colorScheme;

  @override
  WidgetStateProperty<Color?>? get backgroundColor => _FilledButtonColor(_colorScheme.secondary);

  @override
  WidgetStateProperty<Color?>? get foregroundColor => _FilledButtonColor(_colorScheme.onSecondary);

  @override
  WidgetStateProperty<Color?>? get overlayColor => _ButtonOverlayColor(_colorScheme.onSecondary);

  @override
  WidgetStateProperty<Color?>? get iconColor => _FilledButtonColor(_colorScheme.onSecondary);
}

class FilledButtonErrorStyle extends ButtonStyle with _ButtonExpandedForeground {
  FilledButtonErrorStyle(this.context, {super.visualDensity, this.expanded = true});

  final BuildContext context;
  @override
  final bool expanded;

  late final ThemeData _theme = Theme.of(context);
  late final ColorScheme _colorScheme = _theme.colorScheme;

  @override
  WidgetStateProperty<Color?>? get backgroundColor => _FilledButtonColor(_colorScheme.error);

  @override
  WidgetStateProperty<Color?>? get foregroundColor => _FilledButtonColor(_colorScheme.onError);

  @override
  WidgetStateProperty<Color?>? get overlayColor => _ButtonOverlayColor(_colorScheme.onError);

  @override
  WidgetStateProperty<Color?>? get iconColor => _FilledButtonColor(_colorScheme.onError);
}

class FilledButtonNeutralStyle extends ButtonStyle with _ButtonExpandedForeground {
  FilledButtonNeutralStyle(this.context, {super.visualDensity, this.expanded = true});

  final BuildContext context;
  @override
  final bool expanded;

  late final ThemeData _theme = Theme.of(context);
  late final ColorScheme _colorScheme = _theme.colorScheme;

  @override
  WidgetStateProperty<Color?>? get backgroundColor => _FilledButtonColor(_colorScheme.surfaceContainerHighest);

  @override
  WidgetStateProperty<Color?>? get foregroundColor => _FilledButtonColor(_colorScheme.onSurface);

  @override
  WidgetStateProperty<Color?>? get overlayColor => _ButtonOverlayColor(_colorScheme.onSurface);

  @override
  WidgetStateProperty<Color?>? get iconColor => _FilledButtonColor(_colorScheme.onSurface);
}
