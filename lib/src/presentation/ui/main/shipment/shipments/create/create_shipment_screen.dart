import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/shipment_bloc.dart';
import '../logic/shipment_event.dart';
import 'logic/create_invoice_cubit.dart';
import 'logic/create_invoice_state.dart';

class CreateShipmentScreen extends StatelessWidget {
  const CreateShipmentScreen({super.key});

  Future<void> _onStatusChanged(BuildContext context, CreateShipmentState state) async {
    if (state.status case ProgressStatusSuccess<PartialShipmentData>(result: PartialShipmentData data)) {
      showSuccessMessage(context: context, content: context.localizations.shipmentCreatedSuccessMessage);
      context.read<ShipmentsBloc>().add(const ShipmentPageChanged(page: 1));
      context.replace('/shipment/shipment/edit/${data.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return CreateShipmentCubit(
          loadingHandler: LoadingDialogHandler(context: context),
          shipmentRepository: RepositoryProvider.of(context),
        )..fetchFormData();
      },
      child: BlocListener<CreateShipmentCubit, CreateShipmentState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _CreateShipmentView(),
      ),
    );
  }
}

class _CreateShipmentView extends StatelessWidget {
  const _CreateShipmentView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.newShipmentScreenTitle)),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<CreateShipmentCubit, CreateShipmentState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<CreateShipmentCubit>().save() : null,
                  child: Text(localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _CreateShipmentForm(),
    );
  }
}

class _CreateShipmentForm extends StatefulWidget {
  const _CreateShipmentForm();

  @override
  State<_CreateShipmentForm> createState() => _CreateShipmentFormState();
}

class _CreateShipmentFormState extends State<_CreateShipmentForm> {
  @override
  Widget build(BuildContext context) {
    final languageCode = context.locale.languageCode;
    final localizations = context.localizations;

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: CompatConstrainedBox(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.normal),
              child: Column(
                spacing: Spacing.normal,
                children: [
                  Builder(
                    builder: (context) {
                      final types = context.select<CreateShipmentCubit, List<ShipmentTypeData>>(
                        (cubit) => cubit.state.formData.data?.shipmentType ?? [],
                      );
                      final typeInput = context.select<CreateShipmentCubit, ShipmentTypeInput>(
                        (cubit) => cubit.state.typeInput,
                      );

                      return DropdownButtonFormField<int>(
                        value: types.isEmpty ? null : typeInput.value,
                        items: List.generate(types.length, (index) {
                          final shipmentType = types[index];
                          return DropdownMenuItem(
                            value: shipmentType.id,
                            child: Text(
                              shipmentType.name.byLocale(languageCode),
                              softWrap: false,
                              overflow: TextOverflow.fade,
                            ),
                          );
                        }),
                        isExpanded: true,
                        onChanged: (value) {
                          if (value != null) {
                            context.read<CreateShipmentCubit>().onTemplateChanged(value);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: localizations.selectShipmentTypeFieldHint,
                          labelText: localizations.shipmentTypeFieldLabel,
                          errorText: switch (typeInput.displayError) {
                            ShipmentTypeInputError.required => localizations.errorShipmentTypeRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
