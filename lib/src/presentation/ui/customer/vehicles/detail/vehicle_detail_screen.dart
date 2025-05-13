import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/delivery_status_type_helper.dart';
import 'package:melegush/src/presentation/logic/vehicle_detail.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

part 'widgets/characteristics.dart';
part 'widgets/delivery_history.dart';
part 'widgets/photos.dart';

class CustomerVehicleDetailScreen extends StatelessWidget {
  const CustomerVehicleDetailScreen({super.key, required this.id, this.vehicleData});

  final int id;
  final LogisticVehicleData? vehicleData;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return VehicleDetailCubit(id: id, vehicleData: vehicleData, logisticRepository: RepositoryProvider.of(context))
          ..fetch();
      },
      child: const _VehicleDetailView(),
    );
  }
}

class _VehicleDetailView extends StatelessWidget {
  const _VehicleDetailView();

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.vehicleDetailsScreenTitle)),
      body: const _VehicleDetailContentView(),
    );
  }
}

class _VehicleDetailContentView extends StatelessWidget {
  const _VehicleDetailContentView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    final data = context.select<VehicleDetailCubit, LogisticVehicleData?>((cubit) => cubit.state.data);
    if (data == null) {
      final loading = context.select<VehicleDetailCubit, bool>((cubit) => cubit.state.loading);
      return Visibility(visible: loading, child: const LoadingIndicator());
    }

    return SingleChildScrollView(
      child: Column(
        spacing: Spacing.normal,
        children: [
          Column(
            children: [
              Text('ID: ${data.id}', style: TextStyle(color: colorScheme.primary.withAlpha(200))),
              Text(
                '${data.manufacturer} - ${data.model}',
                style: textTheme.headlineSmall?.copyWith(color: colorScheme.primary),
              ),
            ],
          ),
          if (data.photos.isNotEmpty) _VehiclePhotosView(photos: data.photos),
          SafeArea(
            top: false,
            bottom: false,
            minimum: const EdgeInsets.symmetric(horizontal: Spacing.normal),
            child: Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    titleTextStyle: textTheme.titleMedium,
                    title: Text(localizations.vehicleTitleInformationTitle),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.small, Spacing.normal, Spacing.normal),
                    child: Column(
                      spacing: Spacing.small,
                      children: [
                        Row(
                          textBaseline: TextBaseline.alphabetic,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(child: Text('Title Received Date', style: textTheme.bodySmall)),
                            Flexible(
                              child: Text(
                                data.title?.titleReceivedDate?.toLocalString(AppConstants.localDateFormat) ?? '-',
                                style: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          textBaseline: TextBaseline.alphabetic,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(child: Text('Title', style: textTheme.bodySmall)),
                            Flexible(
                              child: Text(
                                data.title?.isTitle ?? false ? localizations.yesLabel : localizations.noLabel,
                                style: TextStyle(color: colorScheme.primary),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          textBaseline: TextBaseline.alphabetic,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(child: Text('Title Type', style: textTheme.bodySmall)),
                            Flexible(
                              child: Text(data.title?.titleType ?? '-', style: TextStyle(color: colorScheme.primary)),
                            ),
                          ],
                        ),
                        Row(
                          textBaseline: TextBaseline.alphabetic,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(child: Text('Title Number', style: textTheme.bodySmall)),
                            Flexible(
                              child: Text(data.title?.titleNo ?? '-', style: TextStyle(color: colorScheme.primary)),
                            ),
                          ],
                        ),
                        Row(
                          textBaseline: TextBaseline.alphabetic,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(child: Text('Title State', style: textTheme.bodySmall)),
                            Flexible(
                              child: Text(data.title?.titleState ?? '-', style: TextStyle(color: colorScheme.primary)),
                            ),
                          ],
                        ),
                        Row(
                          textBaseline: TextBaseline.alphabetic,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(child: Text('Title Amount', style: textTheme.titleMedium)),
                            Flexible(
                              child: Text(
                                data.title?.titleAmount == null ? '-' : '\$${data.title?.titleAmount}',
                                style: TextStyle(color: colorScheme.primary, fontSize: 20, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (data.documents.isNotEmpty) ...[
                    const Divider(indent: Spacing.normal, endIndent: Spacing.normal),
                    const Gap(Spacing.small),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: Spacing.xSmall,
                      children: List.generate(data.documents.length, (index) {
                        final document = data.documents[index];

                        return _DocumentItemView(document: document);
                      }),
                    ),
                    const Gap(Spacing.normal),
                  ],
                ],
              ),
            ),
          ),
          if (data.characteristics != null) _VehicleCharacteristics(data: data),
          _DeliveryHistoryTile(data: data),
          Gap(context.mediaQueryPadding.bottom + Spacing.normal),
        ],
      ),
    );
  }
}

class _DocumentItemView extends StatelessWidget {
  const _DocumentItemView({required this.document});

  final LogisticDocumentData document;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    final fileSizeInBytes = document.file.fileSize;
    final fileSizeInKb = fileSizeInBytes / 1024;
    final fileSizeInMb = fileSizeInKb / 1024;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.normal, vertical: Spacing.small),
      child: Row(
        spacing: Spacing.small,
        children: [
          Material(
            color: colorScheme.primaryContainer,
            borderRadius: ShapeBorderRadius.small,
            child: Padding(
              padding: const EdgeInsets.all(Spacing.small),
              child: SvgIcon(SvgIcons.document, color: colorScheme.onPrimaryContainer),
            ),
          ),
          Column(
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
                  ],
                ),
                style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
