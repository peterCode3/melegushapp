part of '../vehicle_detail_screen.dart';

class _VehiclePhotosView extends StatefulWidget {
  const _VehiclePhotosView({required this.photos});

  final List<LogisticVehiclePhoto> photos;

  @override
  State<_VehiclePhotosView> createState() => _VehiclePhotosViewState();
}

class _VehiclePhotosViewState extends State<_VehiclePhotosView> {
  int? _selectedPhotoCategoryId = -1;
  late final PageController _pageController;
  late final ScrollController _thumbnailsScrollController;
  Set<LogisticPhotoCategoryData> _photoCategories = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _thumbnailsScrollController = ScrollController();
    _arrangeData();
  }

  @override
  void didUpdateWidget(covariant _VehiclePhotosView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.photos != oldWidget.photos) {
      _arrangeData();
    }
  }

  @override
  void dispose() {
    _thumbnailsScrollController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _arrangeData() {
    Set<LogisticPhotoCategoryData> photoCategories = {};
    for (final element in widget.photos) {
      photoCategories.add(element.category);
    }
    _photoCategories = photoCategories;
    if (!_photoCategories.any((element) => element.id == _selectedPhotoCategoryId)) {
      _selectedPhotoCategoryId = _photoCategories.firstOrNull?.id;
    }
  }

  void _photoCategorySelected(int id) {
    if (id == _selectedPhotoCategoryId) return;
    setState(() {
      _selectedPhotoCategoryId = id;
    });
    _pageController.jumpToPage(0);
    _thumbnailsScrollController.jumpTo(0);
  }

  void _onPageChanged(int index) {
    if (_thumbnailsScrollController.hasClients && _thumbnailsScrollController.positions.isNotEmpty) {
      double scrollPosition = index * 72 + ((index - 1) * 8);
      _thumbnailsScrollController.animateTo(
        scrollPosition.clamp(
          _thumbnailsScrollController.position.minScrollExtent,
          _thumbnailsScrollController.position.maxScrollExtent,
        ),
        duration: Durations.medium2,
        curve: Curves.ease,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    final photos = widget.photos.where((element) => element.category.id == _selectedPhotoCategoryId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.small),
          child: Column(
            spacing: Spacing.normal,
            children: [
              SizedBox(
                height: 240,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: photos.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final data = photos.elementAt(index).file;
                    return Hero(
                      tag: 'image_${data.id}',
                      child: NetworkImageBuilder(
                        imageUrl: data.file,
                        borderRadius: ShapeBorderRadius.small,
                        fit: BoxFit.contain,
                        placeholderBuilder: (context) => const CommonShimmer(child: Material()),
                        onPressed: () {
                          showMultiImageViewer(
                            context: context,
                            initialIndex: index,
                            images: widget.photos.map((e) => e.file).toList(growable: false),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                height: 12,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return _ImagesIndicator(
                      availableWidth: constraints.maxWidth,
                      totalImages: photos.length,
                      pageController: _pageController,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Spacing.medium,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.normal),
              child: Text(localizations.photosTitle, style: textTheme.titleMedium),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.normal),
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: Spacing.small,
                children: List.generate(_photoCategories.length, (index) {
                  final photoCategory = _photoCategories.elementAt(index);
                  bool selected = photoCategory.id == _selectedPhotoCategoryId;

                  final backgroundColor = selected ? colorScheme.primaryContainer : colorScheme.surfaceContainer;
                  final foregroundColor = selected ? colorScheme.onPrimaryContainer : colorScheme.onSurfaceVariant;

                  return Material(
                    color: backgroundColor,
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _photoCategorySelected(photoCategory.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
                        child: Text(
                          photoCategory.name.byLocale(languageCode),
                          style: TextStyle(color: foregroundColor),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                controller: _thumbnailsScrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Spacing.normal),
                itemCount: photos.length,
                separatorBuilder: (context, index) => const Gap(Spacing.small),
                itemBuilder: (context, index) {
                  final photo = photos.elementAt(index);

                  return ListenableBuilder(
                    listenable: _pageController,
                    builder: (context, child) {
                      if (_pageController.pageIndex == index) {
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: ShapeBorderRadius.small,
                            border: Border.all(color: colorScheme.primary, width: 2),
                          ),
                          position: DecorationPosition.foreground,
                          child: child,
                        );
                      }
                      return child!;
                    },
                    child: NetworkImageBuilder(
                      imageUrl: photo.file.file,
                      width: 72,
                      fit: BoxFit.cover,
                      borderRadius: ShapeBorderRadius.small,
                      placeholderBuilder: (context) => const CommonShimmer(child: Material()),
                      onPressed: () => _pageController.jumpToPage(index),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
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
    double viewportFraction = 12 / widget.availableWidth;
    _pageController = PageController(viewportFraction: viewportFraction, initialPage: widget.pageController.pageIndex);
    widget.pageController.addListener(_pageChangeListener);
  }

  @override
  void didUpdateWidget(covariant _ImagesIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.availableWidth != oldWidget.availableWidth) {
      final currentPageController = _pageController;
      _pageController = PageController(
        viewportFraction: 12 / widget.availableWidth,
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
            foregroundDecoration:
                _currentIndex == index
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
