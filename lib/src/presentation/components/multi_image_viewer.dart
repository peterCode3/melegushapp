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
  late final PageController _imagesPageController;
  bool _slideShowEnabled = false;

  @override
  void initState() {
    super.initState();
    _imagesPageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _imagesPageController.dispose();
    super.dispose();
  }

  void _onImageSelected(int index) {
    _imagesPageController.animateToPage(index, duration: Durations.medium2, curve: Curves.ease);
    if (index == widget.images.length - 1 && _slideShowEnabled) {
      _toggleSlideShow();
    }
  }

  void _toggleSlideShow() {
    setState(() {
      _slideShowEnabled = !_slideShowEnabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;
    return Scaffold(
      appBar: AppToolbar(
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
          controller: _imagesPageController,
          physics: const NeverScrollableScrollPhysics(),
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
      bottomNavigationBar: Material(
        child: SafeArea(
          left: false,
          right: false,
          minimum: const EdgeInsets.symmetric(vertical: Spacing.small),
          child: Container(
            height: 84,
            padding: const EdgeInsets.symmetric(vertical: Spacing.xSmall),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return _ImagePreviews(
                  availableWidth: constraints.maxWidth,
                  images: widget.images,
                  initialIndex: widget.initialIndex,
                  slideShowEnabled: _slideShowEnabled,
                  onImageSelected: _onImageSelected,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ImagePreviews extends StatefulWidget {
  const _ImagePreviews({
    required this.availableWidth,
    required this.images,
    required this.initialIndex,
    required this.slideShowEnabled,
    required this.onImageSelected,
  });

  final double availableWidth;
  final List<FileAttachment> images;
  final int initialIndex;
  final bool slideShowEnabled;
  final void Function(int index) onImageSelected;

  @override
  State<_ImagePreviews> createState() => _ImagePreviewsState();
}

class _ImagePreviewsState extends State<_ImagePreviews> {
  PageController? _pageController;
  Timer? _timer;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    double viewportFraction = 64 / widget.availableWidth;
    _pageController = PageController(viewportFraction: viewportFraction, initialPage: widget.initialIndex);
  }

  @override
  void didUpdateWidget(covariant _ImagePreviews oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.availableWidth != oldWidget.availableWidth) {
      final currentPageController = _pageController;
      _pageController = PageController(viewportFraction: 64 / widget.availableWidth, initialPage: widget.initialIndex);
      currentPageController?.dispose();
    }

    if (widget.slideShowEnabled != oldWidget.slideShowEnabled) {
      if (widget.slideShowEnabled) {
        _enableSlideShow();
      } else {
        _timer?.cancel();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController?.dispose();
    super.dispose();
  }

  void _onPageChanged(int value) {
    setState(() {
      _currentIndex = value;
    });
    widget.onImageSelected(value);
  }

  void _onPageSelected(int index) {
    _pageController?.animateToPage(index, duration: Durations.medium2, curve: Curves.ease);
  }

  void _enableSlideShow() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageController?.hasClients == true) {
        if (_currentIndex < widget.images.length - 1) {
          _pageController?.nextPage(duration: Durations.medium2, curve: Curves.ease);
        } else {
          _pageController?.jumpToPage(0);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return PageView.builder(
      controller: _pageController,
      itemCount: widget.images.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (context, index) {
        final image = widget.images.elementAt(index);

        return AnimatedContainer(
          duration: Durations.medium2,
          padding: _currentIndex == index ? EdgeInsets.zero : const EdgeInsets.all(Spacing.xSmall),
          foregroundDecoration:
              _currentIndex == index
                  ? BoxDecoration(
                    borderRadius: ShapeBorderRadius.small,
                    border: Border.all(color: colorScheme.primary, width: 2),
                  )
                  : const BoxDecoration(borderRadius: ShapeBorderRadius.small),
          child: NetworkImageBuilder(
            imageUrl: image.file,
            borderRadius: ShapeBorderRadius.small,
            placeholderBuilder: (context) => const CommonShimmer(child: Material()),
            onPressed: () {
              _onPageSelected(index);
            },
          ),
        );
      },
    );
  }
}
