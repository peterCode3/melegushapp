import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/presentation/resources/constraints.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class PaginationDataTableFooter extends StatefulWidget {
  const PaginationDataTableFooter({
    super.key,
    required this.totalPages,
    required this.currentPage,
    required this.onPageChanged,
    required this.onNextPage,
    required this.onPreviousPage,
  });

  final int totalPages;
  final int currentPage;
  final void Function(int page) onPageChanged;
  final VoidCallback onNextPage;
  final VoidCallback onPreviousPage;

  @override
  State<PaginationDataTableFooter> createState() => _PaginationDataTableFooterState();
}

class _PaginationDataTableFooterState extends State<PaginationDataTableFooter> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _adjustScrollPosition();
    });
  }

  @override
  void didUpdateWidget(covariant PaginationDataTableFooter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentPage != oldWidget.currentPage) {}
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _adjustScrollPosition() {
    final availableWidth = _scrollController.position.viewportDimension;
    final maxScrollWidth = _scrollController.position.maxScrollExtent;
    double itemStartPosition = (widget.currentPage - 1) * 56;

    final scrollOffset = (itemStartPosition - ((availableWidth - 48) / 2)).clamp(0.0, maxScrollWidth);
    _scrollController.animateTo(scrollOffset, duration: Durations.short2, curve: Curves.linear);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    Widget child = ListView.separated(
      shrinkWrap: true,
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      itemCount: widget.totalPages,
      separatorBuilder: (context, index) => const Gap(Spacing.small),
      itemBuilder: (context, index) {
        final page = index + 1;
        return _PageButton(
          pageLabel: page.toString(),
          selected: page == widget.currentPage,
          onPressed: () => widget.onPageChanged(page),
        );
      },
    );

    final buttonStyle = IconButton.styleFrom(foregroundColor: colorScheme.primary, fixedSize: const Size.square(48));

    return Material(
      color: colorScheme.surfaceContainerLow,
      shape: LinearBorder(side: BorderSide(color: colorScheme.outline), top: const LinearBorderEdge()),
      child: BottomPersistenceBar(
        constraints: LayoutConstraints.medium,
        direction: Axis.horizontal,
        spacing: Spacing.xSmall,
        minimum: const EdgeInsets.symmetric(vertical: Spacing.medium, horizontal: Spacing.small),
        children: [
          IconButton(
            style: buttonStyle,
            splashRadius: 24,
            onPressed: widget.currentPage == 1 ? null : widget.onPreviousPage,
            icon: const SvgIcon(SvgIcons.arrowLeft),
          ),
          Expanded(child: Center(heightFactor: 1.0, child: SizedBox(height: 48, child: child))),
          IconButton(
            style: buttonStyle,
            splashRadius: 24,
            onPressed: widget.currentPage == widget.totalPages ? null : widget.onNextPage,
            icon: const SvgIcon(SvgIcons.arrowRight),
          ),
        ],
      ),
    );
  }
}

class _PageButton extends StatelessWidget {
  const _PageButton({required this.pageLabel, required this.selected, this.onPressed});

  final String pageLabel;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colorScheme = theme.colorScheme;

    final foregroundColor = selected ? colorScheme.onPrimaryContainer : colorScheme.onSurface;
    final backgroundColor = selected ? colorScheme.primaryContainer : colorScheme.surfaceContainerHigh;
    final borderSide = selected ? BorderSide(color: foregroundColor) : BorderSide.none;

    return Material(
      color: backgroundColor,
      shape: Shapes.small.copyWith(side: borderSide),
      textStyle: theme.textTheme.labelLarge?.copyWith(color: foregroundColor),
      child: InkWell(
        borderRadius: ShapeBorderRadius.small,
        onTap: onPressed,
        child: SizedBox.square(dimension: 48, child: Center(child: Text(pageLabel))),
      ),
    );
  }
}
