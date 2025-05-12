import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'components.dart';

class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.title,
    required this.onPressed,
    this.icon,
    this.trailing,
    this.autoImplyTrailing = true,
    this.color,
    this.contentPadding,
  });

  final Widget? icon;
  final Widget title;
  final Widget? trailing;
  final Color? color;
  final bool autoImplyTrailing;
  final VoidCallback onPressed;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);

    Widget? trailing = this.trailing;
    if (trailing == null && autoImplyTrailing) {
      trailing = const Icon(Icons.chevron_right_rounded);
    }

    if (trailing != null) {
      trailing = IconTheme.merge(data: IconThemeData(color: colorScheme.onSurfaceVariant), child: trailing);
    }

    return ListTile(
      shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.outline)),
      tileColor: colorScheme.surfaceContainerLowest,
      titleTextStyle: textTheme.labelLarge,
      leadingAndTrailingTextStyle: textTheme.bodyMedium,
      contentPadding: contentPadding ?? const EdgeInsetsDirectional.only(start: Spacing.normal, end: Spacing.small),
      iconColor: color ?? colorScheme.onPrimaryContainer,
      textColor: color,
      onTap: onPressed,
      leading: icon,
      title: title,
      trailing: trailing,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget?>('icon', icon));
    properties.add(DiagnosticsProperty<Widget>('title', title));
    properties.add(DiagnosticsProperty<Widget?>('trailing', trailing));
    properties.add(ColorProperty('color', color));
    properties.add(DiagnosticsProperty<bool>('autoImplyTrailing', autoImplyTrailing));
    properties.add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
    properties.add(DiagnosticsProperty<EdgeInsetsGeometry?>('contentPadding', contentPadding));
  }
}

class SliverMenuList extends StatelessWidget {
  const SliverMenuList({super.key, required this.items});

  final List<Widget> items;

  Widget? _itemBuilder(BuildContext context, int index) {
    final child = items[index];
    return CompatConstrainedBox(child: child);
  }

  Widget? _separatorBuilder(BuildContext context, int index) {
    return const Gap(Spacing.small);
  }

  @override
  Widget build(BuildContext context) {
    return SliverSafeArea(
      top: false,
      bottom: false,
      minimum: const EdgeInsets.symmetric(horizontal: Spacing.medium),
      sliver: SliverList.separated(
        itemCount: items.length,
        itemBuilder: _itemBuilder,
        separatorBuilder: _separatorBuilder,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<Widget>('items', items));
  }
}

class GridMenuTile extends StatelessWidget {
  const GridMenuTile({super.key, required this.title, required this.onPressed});

  final Widget title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);

    return Card(
      color: colorScheme.surfaceContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.medium),
          child: Center(
            child: DefaultTextStyle.merge(style: textTheme.bodyLarge, textAlign: TextAlign.center, child: title),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('title', title));
    properties.add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed));
  }
}
