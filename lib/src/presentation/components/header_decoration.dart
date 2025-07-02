import 'package:flutter/material.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';

import 'image.dart';

class HeaderDecoration extends StatefulWidget {
  const HeaderDecoration({required Key super.key});

  @override
  State<HeaderDecoration> createState() => _HeaderDecorationState();
}

class _HeaderDecorationState extends State<HeaderDecoration> {
  final ValueNotifier<double> _heightNotifier = ValueNotifier(96);
  ScrollController? _effectiveScrollController;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scrollController = PrimaryScrollController.of(context);
    if (scrollController != _effectiveScrollController) {
      _setScrollController(scrollController);
    }
  }

  @override
  void dispose() {
    _effectiveScrollController?.removeListener(_scrollListener);
    _heightNotifier.dispose();
    super.dispose();
  }

  void _setScrollController(ScrollController controller) {
    _effectiveScrollController = controller;
    _effectiveScrollController?.addListener(_scrollListener);
    _scrollListener();
  }

  void _scrollListener() {
    try {
      final scrollOffset = _effectiveScrollController?.hasClients ?? false
          ? _effectiveScrollController?.offset ?? 0
          : _effectiveScrollController?.initialScrollOffset ?? 0;

      _heightNotifier.value = scrollOffset > 96 ? 0 : 96.0 - scrollOffset;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;

    return ValueListenableBuilder(
      valueListenable: _heightNotifier,
      builder: (context, height, child) {
        final effectiveHeight = context.mediaQueryPadding.top + height;
        return SizedBox(height: effectiveHeight, child: child!);
      },
      child: Material(
        color: colorScheme.primary,
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                PositionedDirectional(
                  top: 0,
                  start: constraints.maxWidth - 180,
                  child: const SvgImageFromAsset(
                    VectorImages.headerDecoration,
                    alignment: Alignment(0.5, 0),
                    width: 240,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
