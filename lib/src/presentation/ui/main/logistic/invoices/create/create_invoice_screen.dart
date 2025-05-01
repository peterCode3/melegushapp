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

import '../logic/invoices_bloc.dart';
import '../logic/invoices_event.dart';
import 'logic/create_invoice_cubit.dart';
import 'logic/create_invoice_state.dart';

class CreateLogisticInvoiceScreen extends StatelessWidget {
  const CreateLogisticInvoiceScreen({super.key});

  Future<void> _onStatusChanged(BuildContext context, CreateLogisticInvoiceState state) async {
    if (state.status case ProgressStatusSuccess<LogisticInvoiceData>(result: LogisticInvoiceData data)) {
      showSuccessMessage(context: context, content: context.localizations.invoiceCreatedSuccessMessage);
      context.read<LogisticInvoicesBloc>().add(const LogisticsInvoicesPageChanged(page: 1));
      context.replace('/logistic/invoice/edit/${data.id}', extra: {'invoice': data});
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return CreateLogisticInvoiceCubit(
          loadingHandler: LoadingDialogHandler(context: context),
          logisticRepository: RepositoryProvider.of(context),
        )..fetchFormData();
      },
      child: BlocListener<CreateLogisticInvoiceCubit, CreateLogisticInvoiceState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _CreateLogisticInvoiceView(),
      ),
    );
  }
}

class _CreateLogisticInvoiceView extends StatelessWidget {
  const _CreateLogisticInvoiceView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    return Scaffold(
      appBar: AppToolbar(title: Text(localizations.newInvoiceScreenTitle)),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<CreateLogisticInvoiceCubit, CreateLogisticInvoiceState, bool>(
              selector: (state) => !state.isPure && state.isValid,
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<CreateLogisticInvoiceCubit>().save() : null,
                  child: Text(localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _CreateLogisticInvoiceForm(),
    );
  }
}

class _CreateLogisticInvoiceForm extends StatefulWidget {
  const _CreateLogisticInvoiceForm();

  @override
  State<_CreateLogisticInvoiceForm> createState() => _CreateLogisticInvoiceFormState();
}

class _CreateLogisticInvoiceFormState extends State<_CreateLogisticInvoiceForm> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    final state = context.read<CreateLogisticInvoiceCubit>().state;
    _nameController = TextEditingController(text: state.nameInput.value);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.localizations;

    return SingleChildScrollView(
      child: SafeArea(
        minimum: const EdgeInsets.all(Spacing.medium),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.normal),
            child: Column(
              spacing: Spacing.normal,
              children: [
                BlocSelector<CreateLogisticInvoiceCubit, CreateLogisticInvoiceState, InvoiceNameInput>(
                  selector: (state) => state.nameInput,
                  builder: (context, nameInput) {
                    return TextFormField(
                      controller: _nameController,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      onChanged: (value) => context.read<CreateLogisticInvoiceCubit>().onNameChanged(value),
                      decoration: InputDecoration(
                        labelText: localizations.nameFieldLabel,
                        errorText: switch (nameInput.displayError) {
                          InvoiceNameInputError.required => localizations.errorNameRequired,
                          null => null,
                        },
                      ),
                    );
                  },
                ),
                Builder(
                  builder: (context) {
                    final templates = context.select<CreateLogisticInvoiceCubit, List<String>>(
                      (cubit) => cubit.state.formData.data?.templates ?? [],
                    );
                    final typeInput = context.select<CreateLogisticInvoiceCubit, InvoiceTemplateInput>(
                      (cubit) => cubit.state.templateInput,
                    );

                    return DropdownButtonFormField<String>(
                      value: templates.isEmpty ? null : typeInput.value,
                      items: List.generate(templates.length, (index) {
                        final template = templates[index];
                        return DropdownMenuItem(value: template, child: Text(template));
                      }),
                      onChanged: (value) {
                        if (value != null) {
                          context.read<CreateLogisticInvoiceCubit>().onTemplateChanged(value);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: localizations.selectTemplateFieldHint,
                        labelText: localizations.templateFieldLabel,
                        errorText: switch (typeInput.displayError) {
                          InvoiceTemplateInputError.required => localizations.errorTemplateRequired,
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
    );
  }
}
