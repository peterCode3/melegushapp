import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/manage_vehicle_cubit.dart';

class VehicleDocumentsView extends StatelessWidget {
  const VehicleDocumentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme) = context.theme;
    final localizations = context.localizations;

    return Card(
      child: Column(
        children: [
          ListTile(title: Text(localizations.documentsTitle)),
          const Divider(),
          Builder(
            builder: (context) {
              final documents = context.select<ManageLogisticVehicleCubit, List<DocumentForm>>(
                (cubit) => cubit.state.documents,
              );

              if (documents.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(Spacing.normal),
                  child: Text(
                    localizations.emptyDocumentMessage,
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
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
            onPressed: () => context.read<ManageLogisticVehicleCubit>().addDocument(),
            icon: const SvgIcon(SvgIcons.add),
            label: Text(localizations.addButtonLabel),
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
    final localizations = context.localizations;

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
                  labelText: localizations.nameFieldLabel,
                  errorText: switch (widget.documentForm.nameInput.displayError) {
                    DocumentNameInputError.required => localizations.errorNameRequired,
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
