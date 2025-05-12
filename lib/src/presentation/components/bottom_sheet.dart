import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

Future<T?> showCommonBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool showDragHandle = true,
  bool consumeViewInsets = true,
  bool isDismissible = true,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    scrollControlDisabledMaxHeightRatio: 1.0,
    isDismissible: isDismissible,
    useSafeArea: true,
    builder: (context) {
      return _CommonBottomSheet(
        builder: builder,
        showDragHandle: showDragHandle,
        isScrollControlled: isScrollControlled,
        consumeViewInsets: consumeViewInsets,
      );
    },
  );
}

class _CommonBottomSheet extends StatelessWidget {
  const _CommonBottomSheet({
    required this.builder,
    this.showDragHandle = true,
    this.isScrollControlled = true,
    this.consumeViewInsets = true,
  });

  final WidgetBuilder builder;
  final bool showDragHandle;
  final bool isScrollControlled;
  final bool consumeViewInsets;

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (isScrollControlled) {
      content = DraggableScrollableSheet(
        expand: false,
        initialChildSize: 1.0,
        maxChildSize: 1.0,
        minChildSize: 0.75,
        shouldCloseOnMinExtent: true,
        builder: (context, scrollController) {
          return PrimaryScrollController(controller: scrollController, child: Builder(builder: builder));
        },
      );
    } else {
      content = Builder(builder: builder);
    }

    if (showDragHandle) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [if (showDragHandle) const BottomSheetDragHandle(), Flexible(child: content)],
      );
    }

    if (consumeViewInsets) {
      content = Padding(padding: EdgeInsets.only(bottom: context.mediaQueryInsets.bottom), child: content);
    }

    return content;
  }
}

class BottomSheetDragHandle extends StatelessWidget {
  const BottomSheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Size handleSize = theme.bottomSheetTheme.dragHandleSize ?? const Size(32, 4);
    final Color handleColor =
        theme.bottomSheetTheme.dragHandleColor ?? theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5);

    return Semantics(
      label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      container: true,
      child: Material(
        type: MaterialType.transparency,
        child: SizedBox(
          height: 20,
          child: Center(
            child: Container(
              height: handleSize.height,
              width: handleSize.width,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(handleSize.height / 2), color: handleColor),
            ),
          ),
        ),
      ),
    );
  }
}

class BottomSheetLayout extends StatelessWidget {
  const BottomSheetLayout({super.key, required this.content, this.header, this.bottom});

  final Widget? header;
  final Widget content;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (header != null) ...[header!],
              Flexible(child: content),
            ],
          ),
        ),
        if (bottom != null) bottom!,
      ],
    );
  }
}

class BottomSheetHeader extends StatelessWidget implements PreferredSizeWidget {
  const BottomSheetHeader({super.key, required this.title, this.action, this.autoImplyTrailing = true});

  final Widget? title;
  final Widget? action;
  final bool autoImplyTrailing;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget? middle;
    if (title != null) {
      middle = DefaultTextStyle.merge(style: theme.textTheme.titleMedium, textAlign: TextAlign.center, child: title!);
    }

    Widget? trailing = action;
    if (action == null && autoImplyTrailing) {
      trailing = CloseButton(
        style: IconButton.styleFrom(
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          foregroundColor: theme.colorScheme.onSurface,
        ),
      );
    }

    return Material(
      color:
          theme.bottomSheetTheme.modalBackgroundColor ??
          theme.bottomSheetTheme.modalBackgroundColor ??
          theme.colorScheme.surfaceContainerLow,
      shape: LinearBorder(side: BorderSide(color: theme.colorScheme.outline), bottom: const LinearBorderEdge()),
      child: SafeAreaDirectional(
        bottom: false,
        minimum: const EdgeInsetsDirectional.only(start: Spacing.normal, end: Spacing.small),
        child: SizedBox(
          height: kToolbarHeight,
          child: NavigationToolbar(centerMiddle: false, middleSpacing: 0, middle: middle, trailing: trailing),
        ),
      ),
    );
  }
}
