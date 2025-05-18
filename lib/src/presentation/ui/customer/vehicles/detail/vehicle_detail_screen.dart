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
    final languageCode = context.locale.languageCode;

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
              Text(
                '${localizations.idColumnLabel}: ${data.id}',
                style: TextStyle(color: colorScheme.primary.withAlpha(200)),
              ),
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
                  ListTile(titleTextStyle: textTheme.titleMedium, title: Text(localizations.vehicleDetailsTitle)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Spacing.normal, Spacing.small, Spacing.normal, Spacing.normal),
                    child: Column(
                      spacing: Spacing.small,
                      children: [
                        _VehicleInfoTile(
                          title: localizations.manufacturerLabel,
                          value: data.manufacturer,
                          valueTextStyle: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        _VehicleInfoTile(
                          title: localizations.modelLabel,
                          value: data.model,
                          valueTextStyle: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        _VehicleInfoTile(title: localizations.vinNumberLabel, value: data.vin),
                        _VehicleInfoTile(title: localizations.customerLabel, value: data.customer?.fullName ?? '-'),
                        if (data.destination != null)
                          _VehicleInfoTile(
                            title: localizations.deliveryDestinationLabel,
                            value:
                                '${data.destination?.country.byLocale(languageCode)}, ${data.destination?.city.byLocale(languageCode)}',
                          ),
                        if (data.status != null)
                          _VehicleInfoTile(
                            title: localizations.statusLabel,
                            value: data.status?.status?.name.byLocale(languageCode) ?? '-',
                          ),
                        if (data.containerNo != null)
                          _VehicleInfoTile(title: localizations.containerNumberLabel, value: data.containerNo ?? '-'),
                        _VehicleInfoTile(
                          title: localizations.keysLabel,
                          value: data.isKey ? localizations.yesLabel : localizations.noLabel,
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
                        _VehicleInfoTile(
                          title: localizations.titleReceivedDateLabel,
                          value: data.title?.titleReceivedDate?.toLocalString(AppConstants.localDateFormat) ?? '-',
                          valueTextStyle: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        _VehicleInfoTile(
                          title: localizations.titleLabel,
                          value: data.title?.isTitle ?? false ? localizations.yesLabel : localizations.noLabel,
                        ),
                        _VehicleInfoTile(title: localizations.titleTypeLabel, value: data.title?.titleType ?? '-'),
                        _VehicleInfoTile(title: localizations.titleNumberLabel, value: data.title?.titleNo ?? '-'),
                        _VehicleInfoTile(
                          title: localizations.titleStateLabel,
                          value: data.title?.titleState ?? '-',
                          valueTextStyle: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        _VehicleInfoTile(
                          title: localizations.titleAmountLabel,
                          value: data.title?.titleAmount == null ? '-' : '\$${data.title?.titleAmount}',
                          titleTextStyle: textTheme.titleMedium,
                          valueTextStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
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

class _VehicleInfoTile extends StatelessWidget {
  const _VehicleInfoTile({required this.title, required this.value, this.valueTextStyle, this.titleTextStyle});

  final String title;
  final String value;
  final TextStyle? titleTextStyle;
  final TextStyle? valueTextStyle;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Row(
      textBaseline: TextBaseline.alphabetic,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(title, style: titleTextStyle ?? textTheme.bodySmall)),
        Flexible(child: Text(value, style: TextStyle(color: colorScheme.primary).merge(valueTextStyle))),
      ],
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
