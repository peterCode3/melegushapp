import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/helpers/permission_handler.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/vehicles_bloc.dart';
import '../logic/vehicles_event.dart';
import 'logic/manage_vehicle_cubit.dart';
import 'logic/manage_vehicle_state.dart';

class ManageLogisticVehicleScreen extends StatelessWidget {
  const ManageLogisticVehicleScreen({super.key, this.id, this.data});

  final int? id;
  final LogisticVehicleData? data;

  Future<void> _onStatusChanged(BuildContext context, ManageLogisticVehicleState state) async {
    if (state.status case ProgressStatusSuccess<bool>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: 'Vehicle updated successfully!');
      } else {
        showSuccessMessage(context: context, content: 'Vehicle added successfully!');
      }
      context.read<LogisticVehiclesBloc>().add(const LogisticVehiclesPageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageLogisticVehicleCubit(
          id: id,
          data: data,
          loadingHandler: LoadingDialogHandler(context: context),
          photosPermissionHandler: PhotosPermissionHandler(context),
          logisticRepository: RepositoryProvider.of(context),
        );
      },
      child: BlocListener<ManageLogisticVehicleCubit, ManageLogisticVehicleState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageLogisticVehicleView(),
      ),
    );
  }
}

class _ManageLogisticVehicleView extends StatelessWidget {
  const _ManageLogisticVehicleView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Scaffold(
      appBar: const AppToolbar(title: Text('Edit Shipment')),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageLogisticVehicleCubit, ManageLogisticVehicleState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageLogisticVehicleCubit>().save() : null,
                  child: const Text('Save'),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageLogisticVehicleForm(),
    );
  }
}

class _ManageLogisticVehicleForm extends StatefulWidget {
  const _ManageLogisticVehicleForm();

  @override
  State<_ManageLogisticVehicleForm> createState() => _ManageLogisticVehicleFormState();
}

class _ManageLogisticVehicleFormState extends State<_ManageLogisticVehicleForm> {
  @override
  void initState() {
    super.initState();
    final state = context.read<ManageLogisticVehicleCubit>().state;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: Column(spacing: Spacing.medium, children: [const _VehicleDocumentsView()]),
      ),
    );
  }
}

class _VehicleDocumentsView extends StatelessWidget {
  const _VehicleDocumentsView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;

    return Card(
      child: Column(
        children: [
          const ListTile(title: Text('Documents')),
          const Divider(),
          Builder(
            builder: (context) {
              final documents = context.select<ManageLogisticVehicleCubit, List<DocumentForm>>(
                (cubit) => cubit.state.documents,
              );

              if (documents.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(Spacing.normal),
                  child: Text('No Documents Selected!', style: TextStyle(color: colorScheme.onSurfaceVariant)),
                );
              } else {
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: documents.length,
                  padding: EdgeInsets.zero,
                  separatorBuilder: (context, index) {
                    return Divider(
                      indent: Spacing.normal,
                      endIndent: Spacing.normal,
                      color: colorScheme.outlineVariant,
                    );
                  },
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(Spacing.normal),
                      child: _VehicleDocumentForm(documentForm: documents[index], index: index),
                    );
                  },
                );
              }
            },
          ),

          const Divider(),
          TextButton.icon(
            onPressed: () {
              context.read<ManageLogisticVehicleCubit>().addDocument();
            },
            icon: const SvgIcon(SvgIcons.add),
            label: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _VehicleDocumentForm extends StatefulWidget {
  const _VehicleDocumentForm({required this.documentForm, required this.index});

  final int index;
  final DocumentForm documentForm;

  @override
  State<_VehicleDocumentForm> createState() => _VehicleDocumentFormState();
}

class _VehicleDocumentFormState extends State<_VehicleDocumentForm> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.documentForm.nameInput.value);
  }

  @override
  void didUpdateWidget(covariant _VehicleDocumentForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.documentForm.nameInput.value != _controller.text) {
      _controller.text = widget.documentForm.nameInput.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: Spacing.normal,
      children: [
        Row(
          spacing: Spacing.small,
          children: [
            Expanded(
              child: TextFormField(
                controller: _controller,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                onChanged:
                    (value) => context.read<ManageLogisticVehicleCubit>().onDocumentNameChanged(widget.index, value),
                decoration: InputDecoration(
                  labelText: 'Name',
                  errorText: switch (widget.documentForm.nameInput.displayError) {
                    DocumentNameInputError.required => 'Name is required!',
                    null => null,
                  },
                ),
              ),
            ),
            DeleteIconButton(onPressed: () => context.read<ManageLogisticVehicleCubit>().removeDocument(widget.index)),
          ],
        ),
        FileInputField(
          file: widget.documentForm.attachmentFile.value,
          attachment: widget.documentForm.attachment.value,
          onSelectFile: () => context.read<ManageLogisticVehicleCubit>().onDocumentAttachmentSelect(widget.index),
          onRemoveFile: () => context.read<ManageLogisticVehicleCubit>().onDocumentAttachmentRemoved(widget.index),
        ),
      ],
    );
  }
}
