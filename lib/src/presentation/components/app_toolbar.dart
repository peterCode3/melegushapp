import 'dart:math' as math;

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:melegush/src/utils/utils.dart';

import 'icon_buttons.dart';

class AppToolbar extends StatelessWidget implements PreferredSizeWidget {
  const AppToolbar({
    super.key,
    this.title,
    this.leading,
    this.actions,
    this.bottom,
    this.autoImplyLeading = true,
    this.centerTitle,
    this.titleSpacing,
    this.leadingSpacing,
    this.trailingSpacing,
    this.toolbarHeight,
    this.backgroundColor,
    this.foregroundColor,
  });

  final Widget? title;
  final Widget? leading;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool autoImplyLeading;
  final bool? centerTitle;
  final double? titleSpacing;
  final double? leadingSpacing;
  final double? trailingSpacing;
  final double? toolbarHeight;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Size get preferredSize => Size.fromHeight((toolbarHeight ?? kToolbarHeight) + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final appBarTheme = theme.appBarTheme;

    final backgroundColor = this.backgroundColor ?? appBarTheme.backgroundColor ?? theme.colorScheme.surface;
    final foregroundColor = this.foregroundColor ?? appBarTheme.foregroundColor ?? theme.colorScheme.onSurface;
    final iconColor = appBarTheme.iconTheme?.color ?? appBarTheme.foregroundColor ?? theme.colorScheme.onSurface;

    final effectiveTextStyle = const TextStyle()
        .merge(appBarTheme.titleTextStyle ?? theme.textTheme.titleMedium)
        .copyWith(color: foregroundColor);

    Widget? leading = this.leading;
    if (leading == null && autoImplyLeading && (ModalRoute.of(context)?.canPop ?? false)) {
      leading = BackIconButton(onPressed: () => context.navigator.maybePop());
    }

    double? effectiveTitleSpacing = titleSpacing;
    if (leading == null && titleSpacing == null) {
      effectiveTitleSpacing = Spacing.medium;
    }

    Widget? action;
    if (actions?.isNotEmpty ?? false) {
      action = IconButtonTheme(
        data: IconButtonThemeData(style: IconButton.styleFrom(visualDensity: VisualDensity.compact)),
        child: Row(mainAxisSize: MainAxisSize.min, children: actions!),
      );
    }

    return Material(
      color: backgroundColor,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: appBarTheme.systemOverlayStyle ?? const SystemUiOverlayStyle(),
        child: IconTheme(
          data: appBarTheme.iconTheme ?? IconThemeData(color: iconColor),
          child: IconButtonTheme(
            data: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: iconColor)),
            child: CustomMultiChildLayout(
              delegate: _ToolbarLayout(
                toolbarHeight: toolbarHeight ?? kToolbarHeight,
                textDirection: context.textDirection,
                mediaQueryPadding: context.mediaQueryPadding,
                titleSpacing: effectiveTitleSpacing ?? Spacing.none,
                leadingSpacing: leadingSpacing ?? Spacing.none,
                trailingSpacing: trailingSpacing ?? Spacing.none,
                centerTitle: centerTitle ?? appBarTheme.centerTitle ?? true,
                bottomSize: bottom?.preferredSize,
              ),
              children: [
                if (leading != null) LayoutId(id: _ToolbarSlot.leading, child: leading),
                if (action != null) LayoutId(id: _ToolbarSlot.action, child: action),
                if (title != null)
                  LayoutId(
                    id: _ToolbarSlot.title,
                    child: DefaultTextStyle.merge(
                      style: effectiveTextStyle,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      child: title!,
                    ),
                  ),
                if (bottom != null) LayoutId(id: _ToolbarSlot.bottom, child: bottom!),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget?>('title', title));
    properties.add(DiagnosticsProperty<Widget?>('leading', leading));
    properties.add(IterableProperty<Widget>('actions', actions));
    properties.add(DiagnosticsProperty<PreferredSizeWidget?>('bottom', bottom));
    properties.add(DiagnosticsProperty<bool>('autoImplyLeading', autoImplyLeading));
    properties.add(DiagnosticsProperty<bool?>('centerTitle', centerTitle));
    properties.add(DoubleProperty('titleSpacing', titleSpacing));
    properties.add(DoubleProperty('leadingSpacing', leadingSpacing));
    properties.add(DoubleProperty('trailingSpacing', trailingSpacing));
    properties.add(DoubleProperty('toolbarHeight', toolbarHeight));
    properties.add(ColorProperty('backgroundColor', backgroundColor));
    properties.add(ColorProperty('foregroundColor', foregroundColor));
  }
}

enum _ToolbarSlot { leading, title, action, bottom }

class _ToolbarLayout extends MultiChildLayoutDelegate {
  _ToolbarLayout({
    required this.textDirection,
    required this.mediaQueryPadding,
    required this.titleSpacing,
    required this.leadingSpacing,
    required this.trailingSpacing,
    required this.toolbarHeight,
    this.centerTitle = true,
    required this.bottomSize,
  });

  final EdgeInsets mediaQueryPadding;
  final TextDirection textDirection;
  final double titleSpacing;
  final double leadingSpacing;
  final double trailingSpacing;
  final double toolbarHeight;
  final bool centerTitle;
  final Size? bottomSize;

  @override
  Size getSize(BoxConstraints constraints) {
    return Size(
      constraints.maxWidth,
      math.min(constraints.maxHeight, mediaQueryPadding.top + toolbarHeight + (bottomSize?.height ?? 0)),
    );
  }

  @override
  void performLayout(Size size) {
    double leadingWidth = 0.0;
    double trailingWidth = 0.0;

    final effectiveToolbarHeight = math.min(
      size.height - mediaQueryPadding.top - (bottomSize?.height ?? 0),
      toolbarHeight,
    );
    double effectiveStartMargin, effectiveEndMargin;

    effectiveStartMargin = switch (textDirection) {
      TextDirection.ltr => mediaQueryPadding.left,
      TextDirection.rtl => mediaQueryPadding.right,
    };
    effectiveEndMargin = switch (textDirection) {
      TextDirection.ltr => mediaQueryPadding.right,
      TextDirection.rtl => mediaQueryPadding.left,
    };

    if (hasChild(_ToolbarSlot.leading)) {
      final iconConstraints = BoxConstraints(maxWidth: size.width);
      final leadingSize = layoutChild(_ToolbarSlot.leading, iconConstraints);

      double effectiveLeadingSpace = math.max(effectiveStartMargin, leadingSpacing);
      final double leadingX = switch (textDirection) {
        TextDirection.rtl => size.width - leadingSize.width - effectiveLeadingSpace,
        TextDirection.ltr => effectiveLeadingSpace,
      };
      final double leadingY = mediaQueryPadding.top + (effectiveToolbarHeight - leadingSize.height) / 2.0;

      leadingWidth = effectiveLeadingSpace + leadingSize.width;
      positionChild(_ToolbarSlot.leading, Offset(leadingX, leadingY));
    }

    if (hasChild(_ToolbarSlot.action)) {
      final Size trailingSize = layoutChild(_ToolbarSlot.action, BoxConstraints(maxWidth: size.width));

      double effectiveTrailingSpace = math.max(effectiveEndMargin, trailingSpacing);
      final double trailingX = switch (textDirection) {
        TextDirection.ltr => size.width - trailingSize.width - effectiveTrailingSpace,
        TextDirection.rtl => effectiveTrailingSpace,
      };
      final double trailingY = mediaQueryPadding.top + (effectiveToolbarHeight - trailingSize.height) / 2.0;

      trailingWidth = effectiveTrailingSpace + trailingSize.width;
      positionChild(_ToolbarSlot.action, Offset(trailingX, trailingY));
    }

    if (hasChild(_ToolbarSlot.title)) {
      final double availableMaxWidth = math.max(size.width - leadingWidth - trailingWidth - (titleSpacing * 2), 0.0);
      final BoxConstraints constraints = BoxConstraints(maxWidth: availableMaxWidth, maxHeight: effectiveToolbarHeight);
      final Size titleSize = layoutChild(_ToolbarSlot.title, constraints);

      final double titleStartMargin = leadingWidth + titleSpacing;
      double titleStart = titleStartMargin;
      final double titleY = mediaQueryPadding.top + (effectiveToolbarHeight - titleSize.height) / 2.0;

      if (centerTitle) {
        titleStart = (size.width - titleSize.width) / 2.0;
        if (titleStart + titleSize.width > size.width - trailingWidth) {
          titleStart = size.width - trailingWidth - Spacing.small - titleSize.width;
        } else if (titleStart < titleStartMargin) {
          titleStart = titleStartMargin;
        }
      }
      final double titleX = switch (textDirection) {
        TextDirection.rtl => size.width - titleSize.width - titleStart,
        TextDirection.ltr => titleStart,
      };
      positionChild(_ToolbarSlot.title, Offset(titleX, titleY));
    }

    if (hasChild(_ToolbarSlot.bottom)) {
      final BoxConstraints constraints = BoxConstraints.tightFor(
        width: math.min(math.min(bottomSize?.width ?? 0, size.width), 960),
        height: bottomSize?.height,
      );
      final bottomWidgetSize = layoutChild(_ToolbarSlot.bottom, constraints);
      positionChild(
        _ToolbarSlot.bottom,
        Offset((size.width - bottomWidgetSize.width) / 2, effectiveToolbarHeight + mediaQueryPadding.top),
      );
    }
  }

  @override
  bool shouldRelayout(_ToolbarLayout oldDelegate) =>
      oldDelegate.textDirection != textDirection ||
      oldDelegate.mediaQueryPadding != mediaQueryPadding ||
      oldDelegate.titleSpacing != titleSpacing ||
      oldDelegate.leadingSpacing != leadingSpacing ||
      oldDelegate.trailingSpacing != trailingSpacing ||
      oldDelegate.toolbarHeight != toolbarHeight ||
      oldDelegate.centerTitle != centerTitle ||
      oldDelegate.bottomSize != bottomSize;
}
