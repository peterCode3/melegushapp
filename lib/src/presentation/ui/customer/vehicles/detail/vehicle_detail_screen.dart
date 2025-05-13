import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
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
    final languageCode = context.locale.languageCode;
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
            minimum: const EdgeInsets.all(Spacing.normal),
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
                        InfoTableRow(label: Text(localizations.idColumnLabel), child: Text(data.id.toString())),
                        InfoTableRow(label: Text(localizations.manufactureColumnLabel), child: Text(data.manufacturer)),
                        InfoTableRow(label: Text(localizations.modelColumnLabel), child: Text(data.model)),
                        InfoTableRow(label: Text(localizations.vinColumnLabel), child: Text(data.vin)),
                        InfoTableRow(
                          label: Text(localizations.customerColumnLabel),
                          child: Text(data.customer?.fullName ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.deliveryDestinationsColumnLabel),
                          child:
                              data.destination == null
                                  ? Text(localizations.notSpecifiedLabel, style: TextStyle(color: colorScheme.error))
                                  : Text(
                                    '${data.destination?.country.byLocale(languageCode)}, ${data.destination?.city.byLocale(languageCode)}',
                                  ),
                        ),
                        InfoTableRow(
                          label: Text(localizations.statusColumnLabel),
                          child: Text(data.status?.status?.name.byLocale(languageCode) ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.containerNumberColumnLabel),
                          child: Text(data.containerNo ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.keysColumnLabel),
                          child: Text(data.isKey ? localizations.yesLabel : localizations.noLabel),
                        ),
                        InfoTableRow(
                          label: Text(localizations.hybridColumnLabel),
                          child: Text(data.isHybrid ? localizations.yesLabel : localizations.noLabel),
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
                          child: Text(data.characteristics?.year ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.colorColumnLabel),
                          child: Text(data.characteristics?.color ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.lotIdColumnLabel),
                          child: Text(data.characteristics?.lotId ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.buyerIdColumnLabel),
                          child: Text(data.characteristics?.buyerId ?? '-'),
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
                          child: Text((data.title?.isTitle ?? false) ? localizations.yesLabel : localizations.noLabel),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleTypeColumnLabel),
                          child: Text(data.title?.titleType?.toUpperCase() ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleReceivedDateColumnLabel),
                          child: Text(
                            data.title?.titleReceivedDate?.toLocalString(AppConstants.localDateFormat) ?? '-',
                          ),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleNumberColumnLabel),
                          child: Text(data.title?.titleNo ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleStateColumnLabel),
                          child: Text(data.title?.titleState ?? '-'),
                        ),
                        InfoTableRow(
                          label: Text(localizations.titleAmountColumnLabel),
                          child: Text(data.title?.titleAmount ?? '-'),
                        ),
                      ],
                    ),
                  ],
                ),
                if (data.history.isNotEmpty) _DeliveryHistory(history: data.history),
                if (data.documents.isNotEmpty) _DocumentView(documents: data.documents),
              ],
            ),
          ),
          if (data.characteristics != null) const _VehicleCharacteristics(),
          _DeliveryHistoryTile(data: data),
          Gap(context.mediaQueryPadding.bottom + Spacing.normal),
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
