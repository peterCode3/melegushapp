import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/logic/vehicle_detail.dart';
import 'package:melegush/src/utils/utils.dart';

class VehicleInfoScreen extends StatelessWidget {
  const VehicleInfoScreen({super.key, required this.id, this.vehicleData});

  final int id;
  final LogisticVehicleData? vehicleData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return VehicleDetailCubit(id: id, vehicleData: vehicleData, logisticRepository: RepositoryProvider.of(context))
          ..fetch();
      },
      child: const _VehicleInfoView(),
    );
  }
}

class _VehicleInfoView extends StatelessWidget {
  const _VehicleInfoView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(
        leading: BackIconButton(onPressed: () => context.navigator.pop()),
        title: Text(localizations.vehicleInfoScreenTitle),
      ),
      body: const _VehicleInfoContentView(),
    );
  }
}

class _VehicleInfoContentView extends StatelessWidget {
  const _VehicleInfoContentView();

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    final vehicleData = context.select<VehicleDetailCubit, LogisticVehicleData?>((cubit) => cubit.state.data);
    if (vehicleData == null) {
      final loading = context.select<VehicleDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          if (vehicleData.photos.isNotEmpty) _PhotosView(photos: vehicleData.photos),
          SafeArea(
            minimum: const EdgeInsets.all(Spacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Spacing.normal,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Spacing.medium,
                  children: [
                    Text(localizations.mainDataTitle, style: textTheme.titleMedium),
                    InfoTable(
                      children: [
                        InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(vehicleData.id.toString())),
                        InfoTableRow(
                          label: Text(localizations.manufactureColumnLabel),
                          child: Text(vehicleData.manufacturer),
                        ),
                        InfoTableRow(label: Text(localizations.modelColumnLabel), child: Text(vehicleData.model)),
                        InfoTableRow(label: Text(localizations.vinColumnLabel), child: Text(vehicleData.vin)),
                        InfoTableRow(
                          label: Text(localizations.customerColumnLabel),
                          child: Text(vehicleData.customer?.fullName ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.deliveryDestinationsColumnLabel),
                          child:
                              vehicleData.destination == null
                                  ? Text(localizations.notSpecifiedLabel, style: TextStyle(color: colorScheme.error))
                                  : Text(
                                    '${vehicleData.destination?.country.byLocale(languageCode)}, ${vehicleData.destination?.city.byLocale(languageCode)}',
                                  ),
                        ),
                        InfoTableRow(
                          label: Text(localizations.statusColumnLabel),
                          child: Text(vehicleData.status?.status?.name.byLocale(languageCode) ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.containerNumberColumnLabel),
                          child: Text(vehicleData.containerNo ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.keysColumnLabel),
                          child: Text(vehicleData.isKey ? localizations.yesLabel : localizations.noLabel),
                        ),
                        InfoTableRow(
                          label: Text(localizations.hybridColumnLabel),
                          child: Text(vehicleData.isHybrid ? localizations.yesLabel : localizations.noLabel),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Spacing.medium,
                  children: [
                    Text(localizations.vehicleCharacteristicsTitle, style: textTheme.titleMedium),
                    InfoTable(
                      children: [
                        InfoTableRow(
                          label: Text(localizations.yearsOfManufactureColumnLabel),
                          child: Text(vehicleData.characteristics?.year ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.colorColumnLabel),
                          child: Text(vehicleData.characteristics?.color ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.lotIdColumnLabel),
                          child: Text(vehicleData.characteristics?.lotId ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.buyerIdColumnLabel),
                          child: Text(vehicleData.characteristics?.buyerId ?? '-'),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Spacing.medium,
                  children: [
                    Text(localizations.vehicleTitleInformationTitle, style: textTheme.titleMedium),
                    InfoTable(
                      children: [
                        InfoTableRow(
                          label: Text(localizations.titleColumnLabel),
                          child: Text(
                            (vehicleData.title?.isTitle ?? false) ? localizations.yesLabel : localizations.noLabel,
                          ),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleTypeColumnLabel),
                          child: Text(vehicleData.title?.titleType?.toUpperCase() ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleReceivedDateColumnLabel),
                          child: Text(
                            vehicleData.title?.titleReceivedDate?.toLocalString(AppConstants.localDateFormat) ?? '-',
                          ),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleNumberColumnLabel),
                          child: Text(vehicleData.title?.titleNo ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleStateColumnLabel),
                          child: Text(vehicleData.title?.titleState ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleAmountColumnLabel),
                          child: Text(vehicleData.title?.titleAmount ?? '-'),
                        ),
                      ],
                    ),
                  ],
                ),
                if (vehicleData.history.isNotEmpty) _DeliveryHistory(history: vehicleData.history),
                if (vehicleData.documents.isNotEmpty) _DocumentView(documents: vehicleData.documents),
                const Gap(Spacing.medium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryHistory extends StatelessWidget {
  const _DeliveryHistory({required this.history});

  final List<LogisticVehicleStatus> history;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Spacing.medium,
          children: [
            Text(localizations.deliveryHistoryTitle, style: textTheme.titleMedium),
            Column(
              spacing: Spacing.small,
              children: List.generate(history.length, (index) {
                final data = history[index];

                return Row(
                  spacing: Spacing.medium,
                  textBaseline: TextBaseline.alphabetic,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  children: [
                    Text('•', style: TextStyle(color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.w900)),
                    Text(data.datetime?.toLocalString(AppConstants.localDateFormat) ?? '-'),
                    Flexible(child: Text(data.status?.name.byLocale(languageCode) ?? '-')),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotosView extends StatefulWidget {
  const _PhotosView({required this.photos});

  final List<LogisticVehiclePhoto> photos;

  @override
  State<_PhotosView> createState() => _PhotosViewState();
}

class _PhotosViewState extends State<_PhotosView> {
  late final PageController _pageController;
  Set<LogisticPhotoCategoryData> _photoCategories = {};

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _arrangeData();
  }

  @override
  void didUpdateWidget(covariant _PhotosView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.photos != oldWidget.photos) {
      _arrangeData();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _arrangeData() {
    Set<LogisticPhotoCategoryData> photoCategories = {};
    for (final element in widget.photos) {
      photoCategories.add(element.category);
    }
    _photoCategories = photoCategories;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;

    return DefaultTabController(
      length: _photoCategories.length,
      child: Card(
        shape: const RoundedRectangleBorder(),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              splashBorderRadius: ShapeBorderRadius.small,
              labelPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
              indicatorColor: colorScheme.onPrimaryContainer,
              labelColor: colorScheme.onPrimaryContainer,
              onTap: (value) => _pageController.jumpToPage(0),
              tabs: List.generate(_photoCategories.length, (index) {
                final category = _photoCategories.elementAt(index);
                return Tab(text: category.name.byLocale(languageCode));
              }),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.small),
              child: Builder(
                builder: (context) {
                  final tabController = DefaultTabController.of(context);

                  return ListenableBuilder(
                    listenable: tabController,
                    builder: (context, _) {
                      final category = _photoCategories.elementAt(tabController.index);
                      final photos = widget.photos.where((element) => element.category.id == category.id);

                      return Column(
                        spacing: Spacing.normal,
                        children: [
                          SizedBox(
                            height: 240,
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: photos.length,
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
                            height: 8,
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
                      );
                    },
                  );
                },
              ),
            ),
          ],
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
        return AnimatedContainer(
          duration: Durations.medium2,
          padding: _currentIndex == index ? EdgeInsets.zero : const EdgeInsets.all(Spacing.xSmall),
          foregroundDecoration:
              _currentIndex == index
                  ? BoxDecoration(shape: BoxShape.circle, color: colorScheme.primary)
                  : BoxDecoration(shape: BoxShape.circle, color: colorScheme.primaryContainer),
        );
      },
    );
  }
}

class _DocumentView extends StatelessWidget {
  const _DocumentView({required this.documents});

  final List<LogisticDocumentData> documents;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Spacing.medium,
          children: [
            Text(localizations.documentsTitle, style: textTheme.titleMedium),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Spacing.small,
              children: List.generate(documents.length, (index) {
                final document = documents[index];

                final fileSizeInBytes = document.file.fileSize;
                final fileSizeInKb = fileSizeInBytes / 1024;
                final fileSizeInMb = fileSizeInKb / 1024;

                return Card(
                  elevation: 0,
                  color: colorScheme.surfaceContainerHigh,
                  shape: Shapes.small.copyWith(side: BorderSide(color: colorScheme.outline)),
                  child: Padding(
                    padding: const EdgeInsets.all(Spacing.medium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(document.name),
                        Text.rich(
                          TextSpan(
                            children: [
                              if (fileSizeInKb >= 1024) ...[
                                TextSpan(text: fileSizeInMb.toStringAsFixed(2)),
                                const TextSpan(text: ' '),
                                const TextSpan(text: 'MB'),
                              ] else ...[
                                TextSpan(text: fileSizeInKb.toStringAsFixed(2)),
                                const TextSpan(text: ' '),
                                const TextSpan(text: 'KB'),
                              ],
                              const TextSpan(text: ' • ', style: TextStyle(fontWeight: FontWeight.w900)),
                              TextSpan(text: document.file.name),
                            ],
                          ),
                          style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

extension $PageControllerExt on PageController {
  int get pageIndex {
    if (hasClients && positions.isNotEmpty && position.hasPixels && position.hasContentDimensions) {
      return page?.round() ?? 0;
    } else {
      return 0;
    }
  }
}
