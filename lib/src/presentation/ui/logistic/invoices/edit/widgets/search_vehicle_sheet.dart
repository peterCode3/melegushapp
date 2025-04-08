import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/utils/utils.dart';

import '../logic/search_vehicle/search_vehicle_cubit.dart';

class SearchVehicleSheet extends StatelessWidget {
  const SearchVehicleSheet({super.key, required this.invoiceId});

  final int invoiceId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return SearchVehicleCubit(
            invoiceId: invoiceId,
            logisticRepository: RepositoryProvider.of(context));
      },
      child: const _SearchVehicleSheet(),
    );
  }
}

class _SearchVehicleSheet extends StatefulWidget {
  const _SearchVehicleSheet();

  @override
  State<_SearchVehicleSheet> createState() => _SearchVehicleSheetState();
}

class _SearchVehicleSheetState extends State<_SearchVehicleSheet> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();

    super.dispose();
  }

  void _onSearch(String value) {
    setState(() {
      _hasSearched = true;
    });
    context.read<SearchVehicleCubit>().search(value);
  }

  void _onClear() {
    setState(() {
      _hasSearched = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;

    return BottomSheetLayout(
      content: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.all(Spacing.normal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Spacing.small,
          children: [
            SearchInputField(
              controller: _controller,
              focusNode: _focusNode,
              hintText: 'Search VIN',
              onSearch: _onSearch,
              onClear: _onClear,
            ),
            if (_hasSearched)
              Expanded(
                child: BlocBuilder<SearchVehicleCubit, SearchVehicleState>(
                  builder: (context, state) {
                    if (state.loading) {
                      return const Center(child: LoadingIndicator());
                    }

                    if (state.data.isNotEmpty) {
                      return ListView.separated(
                        itemCount: state.data.length,
                        separatorBuilder: (context, index) => const Gap(Spacing.small),
                        itemBuilder: (context, index) {
                          final vehicle = state.data[index];

                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              onTap: () => context.navigator.pop(vehicle),
                              title: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(text: vehicle.manufacturer),
                                    if (vehicle.characteristics?.color != null) ...[
                                      const TextSpan(text: ' - '),
                                      TextSpan(
                                        text: '${vehicle.characteristics?.color}, ${vehicle.characteristics?.year}',
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('VIN : ${vehicle.vin}'),
                                  if (vehicle.customer != null) Text('Customer : ${vehicle.customer!.fullName}'),
                                  if (vehicle.destination != null)
                                    Text(
                                      'Destinations : ${vehicle.destination!.country.byLocale(languageCode)}, '
                                      '${vehicle.destination!.city.byLocale(languageCode)}',
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
