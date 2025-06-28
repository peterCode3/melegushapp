import 'dart:async';

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:extended_image/extended_image.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import 'components.dart';

Future<void> showMultiImageViewer({
  required BuildContext context,
  required List<FileAttachment> images,
  int initialIndex = 0,
}) async {
  assert(images.isNotEmpty);
  assert(initialIndex >= 0 && initialIndex < images.length);

  context.navigator.push(
    MaterialPageRoute<void>(
      builder: (context) {
        return _MultiImageViewer(images: images, initialIndex: initialIndex);
      },
      fullscreenDialog: true,
    ),
  );
}

class _MultiImageViewer extends StatefulWidget {
  const _MultiImageViewer({required this.images, required this.initialIndex});

  final List<FileAttachment> images;
  final int initialIndex;

  @override
  State<_MultiImageViewer> createState() => _MultiImageViewerState();
}

class _MultiImageViewerState extends State<_MultiImageViewer> {
  late final PageController _pageController;
  bool _slideShowEnabled = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _toggleSlideShow() {
    setState(() {
      _slideShowEnabled = !_slideShowEnabled;
    });
    if (_slideShowEnabled) {
      _enableSlideShow();
    } else {
      _timer?.cancel();
    }
  }

  void _enableSlideShow() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageController.hasClients == true) {
        if (_pageController.pageIndex < widget.images.length - 1) {
          _pageController.nextPage(duration: Durations.medium2, curve: Curves.ease);
        } else {
          _toggleSlideShow();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;
    return Scaffold(
      backgroundColor: Colors.black87,
      extendBody: true,
      appBar: AppToolbar(
        backgroundColor: colorScheme.surface,
        actions: [
          IconButton(
            padding: const EdgeInsets.all(Spacing.medium),
            color: _slideShowEnabled ? colorScheme.primary : null,
            onPressed: _toggleSlideShow,
            icon: const SvgIcon(SvgIcons.slidesShow),
          ),
        ],
      ),
      body: Material(
        color: Colors.black87,
        child: PageView.builder(
          controller: _pageController,
          itemCount: widget.images.length,
          itemBuilder: (context, index) {
            final image = widget.images[index];

            return Hero(
              tag: 'image_${image.id}',
              child: ExtendedImage.network(
                key: ValueKey(image.id),
                image.file,
                fit: BoxFit.contain,
                mode: ExtendedImageMode.gesture,
                layoutInsets: const EdgeInsets.all(Spacing.normal),
                initGestureConfigHandler: (state) {
                  return GestureConfig(
                    minScale: 1.0,
                    maxScale: 4.0,
                    animationMinScale: 1.0,
                    animationMaxScale: 4.0,
                    cacheGesture: false,
                    inPageView: true,
                    hitTestBehavior: HitTestBehavior.translucent,
                  );
                },
                loadStateChanged: (state) {
                  switch (state.extendedImageLoadState) {
                    case LoadState.loading:
                      return const Center(child: LoadingIndicator());
                    case LoadState.failed:
                      return const Center(
                        child: SafeArea(
                          minimum: EdgeInsets.all(Spacing.normal),
                          child: EmptyDataView(
                            icon: Icon(Icons.error_outline_outlined, size: 64),
                            title: 'Unable to load file',
                            description: 'We couldn’t load the file. Please check again later.',
                          ),
                        ),
                      );
                    case LoadState.completed:
                      return state.completedWidget;
                  }
                },
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        left: false,
        right: false,
        minimum: const EdgeInsets.symmetric(vertical: Spacing.small),
        child: Container(
          height: 24,
          padding: const EdgeInsets.symmetric(vertical: Spacing.xSmall),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return _ImagesIndicator(
                availableWidth: constraints.maxWidth,
                totalImages: widget.images.length,
                pageController: _pageController,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ImagesIndicator extends StatefulWidget {
  const _ImagesIndicator({required this.pageController, required this.availableWidth, required this.totalImages});

  final PageController pageController;

  final double availableWidth;
  final int totalImages;

  @override
  State<_ImagesIndicator> createState() => _ImagesIndicatorState();
}

class _ImagesIndicatorState extends State<_ImagesIndicator> {
  PageController? _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.pageController.pageIndex;
    double viewportFraction = 16 / widget.availableWidth;
    _pageController = PageController(viewportFraction: viewportFraction, initialPage: widget.pageController.pageIndex);
    widget.pageController.addListener(_pageChangeListener);
  }

  @override
  void didUpdateWidget(covariant _ImagesIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.availableWidth != oldWidget.availableWidth) {
      final currentPageController = _pageController;
      _pageController = PageController(
        viewportFraction: 16 / widget.availableWidth,
        initialPage: widget.pageController.pageIndex,
      );
      currentPageController?.dispose();
    }

    if (widget.pageController != oldWidget.pageController) {
      oldWidget.pageController.removeListener(_pageChangeListener);
      widget.pageController.addListener(_pageChangeListener);
    }
  }

  @override
  void dispose() {
    widget.pageController.removeListener(_pageChangeListener);
    _pageController?.dispose();
    super.dispose();
  }

  void _pageChangeListener() {
    final pageIndex = widget.pageController.pageIndex;
    if (pageIndex != _currentIndex) {
      _pageController?.animateToPage(pageIndex, duration: Durations.medium2, curve: Curves.ease);
    }
  }

  void _onPageChanged(int value) {
    setState(() {
      _currentIndex = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return PageView.builder(
      controller: _pageController,
      itemCount: widget.totalImages,
      onPageChanged: _onPageChanged,
      itemBuilder: (context, index) {
        double size = _currentIndex == index ? 12.0 : (12.0 - (_currentIndex - index).abs() * 2).clamp(6, 12);

        return Center(
          child: AnimatedContainer(
            duration: Durations.medium2,
            padding: _currentIndex == index ? EdgeInsets.zero : const EdgeInsets.all(Spacing.xSmall),
            height: size,
            width: size,
            foregroundDecoration: _currentIndex == index
                ? BoxDecoration(shape: BoxShape.circle, color: colorScheme.primary)
                : BoxDecoration(shape: BoxShape.circle, color: colorScheme.surfaceContainerHighest),
          ),
        );
      },
    );
  }
}

extension on PageController {
  int get pageIndex {
    try {
      if (hasClients && positions.isNotEmpty && position.hasPixels && position.hasContentDimensions) {
        return page?.round() ?? 0;
      } else {
        return 0;
      }
    } catch (e) {
      return 0;
    }
  }
}
