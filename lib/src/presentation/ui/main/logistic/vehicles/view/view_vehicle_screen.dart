import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/delivery_status_type_helper.dart';
import 'package:melegush/src/presentation/helpers/open_file.dart';
import 'package:melegush/src/presentation/helpers/user_permission_helper.dart';
import 'package:melegush/src/presentation/logic/user_profile.dart';
import 'package:melegush/src/presentation/logic/vehicle_detail.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

class ViewVehicleScreen extends StatelessWidget {
  const ViewVehicleScreen({super.key, required this.id, this.vehicleData});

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

    final hasPermission = context.select<UserProfileBloc, UserPermissionChecker>((bloc) => bloc.permissionChecker);

    return Scaffold(
      appBar: AppToolbar(
        leading: BackIconButton(onPressed: () => context.navigator.pop()),
        title: Text(localizations.vehicleInfoScreenTitle),
        actions: [
          if (hasPermission(UserPermissionConstants.editLogisticVehicles))
            BlocSelector<VehicleDetailCubit, VehicleDetailState, LogisticVehicleData?>(
              selector: (state) => state.data,
              builder: (context, data) {
                return Visibility(
                  visible: data != null,
                  child: IconButton(
                    onPressed: () {
                      context.push('/logistic/vehicle/edit/${data!.id}', extra: {'vehicleData': data});
                    },
                    icon: const SvgIcon(SvgIcons.edit),
                  ),
                );
              },
            ),
        ],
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
      child: SafeArea(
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
                      child: vehicleData.destination == null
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
            if (vehicleData.history.isNotEmpty) ...[
              _ExportInformation(history: vehicleData.history),
              _DeliveryHistory(history: vehicleData.history),
            ],
            if (vehicleData.photos.isNotEmpty) _PhotosView(photos: vehicleData.photos),
            if (vehicleData.documents.isNotEmpty) _DocumentView(documents: vehicleData.documents),
            const Gap(Spacing.medium),
          ],
        ),
      ),
    );
  }
}

class _ExportInformation extends StatelessWidget {
  const _ExportInformation({required this.history});

  final List<LogisticVehicleHistory> history;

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
            Text(localizations.shortExportInformationTitle, style: textTheme.titleMedium),
            Column(
              spacing: Spacing.medium,
              children: List.generate(history.length, (index) {
                final data = history[index];

                return InfoTable(
                  backgroundColor: colorScheme.surfaceContainerLow,
                  children: [
                    InfoTableRow(
                      label: Text(localizations.statusLabel),
                      child: Text(data.status?.statusType?.getLabel(context) ?? ''),
                    ),
                    InfoTableRow(
                      label: Text(localizations.exportDateLabel),
                      child: Text(data.exportDate?.toLocalString(AppConstants.localDateFormat) ?? '-'),
                    ),
                    InfoTableRow(
                      label: Text(localizations.etaLabel),
                      child: Text(data.eta?.toLocalString(AppConstants.localDateFormat) ?? '-'),
                    ),
                    InfoTableRow(
                      label: Text(localizations.bookingNumberLabel),
                      child: Text(data.bookingNumber ?? '-'),
                    ),
                    InfoTableRow(
                      label: Text(localizations.loadingDateLabel),
                      child: Text(data.loadingDate?.toLocalString(AppConstants.localDateFormat) ?? '-'),
                    ),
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

class _DeliveryHistory extends StatelessWidget {
  const _DeliveryHistory({required this.history});

  final List<LogisticVehicleHistory> history;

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
                    Text(
                      '•',
                      style: TextStyle(color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.w900),
                    ),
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
  Set<LogisticPhotoCategoryData> _photoCategories = {};

  @override
  void initState() {
    super.initState();
    _arrangeData();
  }

  @override
  void didUpdateWidget(covariant _PhotosView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.photos != oldWidget.photos) {
      _arrangeData();
    }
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
    final localizations = context.localizations;

    return DefaultTabController(
      length: _photoCategories.length,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.small,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Spacing.medium, Spacing.medium, Spacing.medium, Spacing.none),
              child: Text(localizations.photosTitle, style: textTheme.titleMedium),
            ),
            TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              splashBorderRadius: ShapeBorderRadius.small,
              labelPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
              indicatorColor: colorScheme.onPrimaryContainer,
              labelColor: colorScheme.onPrimaryContainer,
              tabs: List.generate(_photoCategories.length, (index) {
                final category = _photoCategories.elementAt(index);
                return Tab(text: category.name.byLocale(languageCode));
              }),
            ),
            Builder(
              builder: (context) {
                final tabController = DefaultTabController.of(context);

                return ListenableBuilder(
                  listenable: tabController,
                  builder: (context, _) {
                    final category = _photoCategories.elementAt(tabController.index);
                    final photos = widget.photos.where((element) => element.category.id == category.id);
                    return GridView.builder(
                      itemCount: photos.length,
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 120,
                        childAspectRatio: 1,
                        mainAxisSpacing: Spacing.normal,
                        crossAxisSpacing: Spacing.normal,
                      ),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(Spacing.medium),
                      itemBuilder: (context, index) {
                        final data = photos.elementAt(index).file;
                        return Hero(
                          tag: 'image_${data.id}',
                          child: NetworkImageBuilder(
                            imageUrl: data.file,
                            borderRadius: ShapeBorderRadius.small,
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
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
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
                  child: InkWell(
                    onTap: () => openFile(context, document.file.file),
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
                                const TextSpan(
                                  text: ' • ',
                                  style: TextStyle(fontWeight: FontWeight.w900),
                                ),
                                TextSpan(text: document.file.name),
                              ],
                            ),
                            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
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
