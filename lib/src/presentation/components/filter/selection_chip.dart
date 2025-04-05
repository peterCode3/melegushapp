import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';

class SelectionChip extends StatelessWidget {
  const SelectionChip({super.key, required this.selected, required this.label, required this.onPressed})
    : _isOutlined = false;

  const SelectionChip.outlined({super.key, required this.selected, required this.label, required this.onPressed})
    : _isOutlined = true;

  final bool selected;
  final String label;
  final VoidCallback onPressed;
  final bool _isOutlined;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: selected ? 1.0 : 0.0),
      curve: Curves.easeOutCubic,
      duration: Durations.medium2,
      builder: (context, value, child) {
        final effectiveBackgroundColor = Color.lerp(colorScheme.surfaceContainerHigh, colorScheme.primary, value);
        final effectiveForegroundColor = Color.lerp(colorScheme.onSurface, colorScheme.onPrimary, value);
        final shape = ShapeBorder.lerp(
          StadiumBorder(side: _isOutlined ? BorderSide(color: colorScheme.outlineVariant) : BorderSide.none),
          const StadiumBorder(side: BorderSide.none),
          value,
        );

        return Material(
          color: effectiveBackgroundColor,
          shape: shape,
          child: InkWell(
            onTap: onPressed,
            customBorder: const StadiumBorder(),
            child: Container(
              constraints: const BoxConstraints(minWidth: 84),
              padding: const EdgeInsetsDirectional.fromSTEB(
                Spacing.medium,
                Spacing.medium,
                Spacing.normal,
                Spacing.medium,
              ),
              child: Center(
                widthFactor: 1.0,
                heightFactor: 1.0,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: Spacing.xSmall),
                        child: ClipRect(
                          clipBehavior: Clip.antiAlias,
                          child: Align(
                            heightFactor: 1.0,
                            widthFactor: value,
                            alignment: Alignment.center,
                            child: Icon(Icons.check_rounded, size: 16, color: effectiveForegroundColor),
                          ),
                        ),
                      ),
                    ),
                    Text(label, style: textTheme.labelLarge?.copyWith(color: effectiveForegroundColor)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
