import 'dart:typed_data';

import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/presentation/ui/logistic/vehicles/manage/logic/manage_vehicle_state.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/manage_vehicle_cubit.dart';

class VehiclePhotosView extends StatelessWidget {
  const VehiclePhotosView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    final photoCategories = context.select<ManageLogisticVehicleCubit, List<LogisticPhotoCategoryData>>(
      (cubit) => cubit.state.formData.data?.vehiclePhotoCategory ?? [],
    );

    if (photoCategories.isEmpty) return const SizedBox.shrink();

    return Card(
      child: DefaultTabController(
        length: photoCategories.length,
        child: Column(
          children: [
            ListTile(title: Text(localizations.photosTitle)),
            const Divider(),
            TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              splashBorderRadius: ShapeBorderRadius.small,
              labelPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
              indicatorColor: colorScheme.onPrimaryContainer,
              labelColor: colorScheme.onPrimaryContainer,
              tabs: List.generate(photoCategories.length, (index) {
                final category = photoCategories.elementAt(index);
                return Tab(text: category.name.byLocale(languageCode));
              }),
            ),
            Builder(
              builder: (context) {
                final tabController = DefaultTabController.of(context);
                final photos = context.select<ManageLogisticVehicleCubit, List<VehiclePhotoForm>>(
                  (cubit) => cubit.state.photos,
                );

                return ListenableBuilder(
                  listenable: tabController,
                  builder: (context, _) {
                    final category = photoCategories.elementAt(tabController.index);
                    final effectivePhotos = photos.where((element) => element.categoryId == category.id);

                    return GridView.builder(
                      itemCount: effectivePhotos.length + 1,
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
                        if (index == effectivePhotos.length) {
                          return Card(
                            shape: Shapes.small,
                            color: colorScheme.primaryContainer,
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => context.read<ManageLogisticVehicleCubit>().selectPhotos(category.id),
                              child: Center(
                                child: SvgIcon(SvgIcons.add, size: 48, color: colorScheme.onPrimaryContainer),
                              ),
                            ),
                          );
                        }

                        final data = effectivePhotos.elementAt(index);

                        if (data.attachmentFile != null) {
                          return FileImageBuilder(key: ValueKey(data.attachmentFile), file: data.attachmentFile!);
                        }

                        if (data.attachment != null) {
                          return NetworkImageBuilder(
                            imageUrl: data.attachment?.file,
                            borderRadius: ShapeBorderRadius.small,
                            placeholderBuilder: (context) => const Material(),
                          );
                        }

                        return const Card();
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

class FileImageBuilder extends StatefulWidget {
  const FileImageBuilder({super.key, required this.file});

  final XFile file;

  @override
  State<FileImageBuilder> createState() => _FileImageBuilderState();
}

class _FileImageBuilderState extends State<FileImageBuilder> {
  late final Future<Uint8List> _imageBytesFuture;

  @override
  void initState() {
    super.initState();
    _imageBytesFuture = widget.file.readAsBytes();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _imageBytesFuture,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ClipRRect(
            borderRadius: ShapeBorderRadius.small,
            child: Image.memory(snapshot.data!, fit: BoxFit.cover),
          );
        }

        return const CommonShimmer(child: Material(shape: Shapes.small));
      },
    );
  }
}
