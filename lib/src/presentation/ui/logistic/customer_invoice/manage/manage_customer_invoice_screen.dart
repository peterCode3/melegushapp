import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/core/base/progress_status.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/helpers/loading_dialog_handler.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../logic/customer_invoice_bloc.dart';
import '../logic/customer_invoice_event.dart';
import 'logic/manage_customer_invoice_cubit.dart';
import 'logic/manage_customer_invoice_state.dart';

class ManageLogisticCustomerInvoiceScreen extends StatelessWidget {
  const ManageLogisticCustomerInvoiceScreen({super.key, this.id, this.invoiceData});

  final int? id;
  final LogisticCustomerInvoiceData? invoiceData;

  Future<void> _onStatusChanged(BuildContext context, ManageLogisticCustomerInvoiceState state) async {
    if (state.status case ProgressStatusSuccess<LogisticCustomerInvoiceData>()) {
      if (state.isEdit) {
        showSuccessMessage(context: context, content: context.localizations.customerInvoiceUpdatedSuccessMessage);
      } else {
        showSuccessMessage(context: context, content: context.localizations.customerInvoiceCreatedSuccessMessage);
      }
      context.read<LogisticCustomerInvoiceBloc>().add(const LogisticsCustomerInvoicePageChanged(page: 1));
      context.navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return ManageLogisticCustomerInvoiceCubit(
          invoiceId: id,
          invoiceData: invoiceData,
          loadingHandler: LoadingDialogHandler(context: context),
          logisticRepository: RepositoryProvider.of(context),
        )..fetchFormData();
      },
      child: BlocListener<ManageLogisticCustomerInvoiceCubit, ManageLogisticCustomerInvoiceState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStatusChanged,
        child: const _ManageLogisticCustomerInvoiceView(),
      ),
    );
  }
}

class _ManageLogisticCustomerInvoiceView extends StatelessWidget {
  const _ManageLogisticCustomerInvoiceView();

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;
    final bool isEdit = context.select<ManageLogisticCustomerInvoiceCubit, bool>((cubit) => cubit.state.isEdit);

    return Scaffold(
      appBar: AppToolbar(title: Text(
          isEdit ? localizations.editCustomerInvoiceScreenTitle : localizations.newCustomerInvoiceScreenTitle)),
      bottomNavigationBar: Material(
        color: colorScheme.surfaceContainer,
        child: BottomPersistenceBar(
          children: [
            BlocSelector<ManageLogisticCustomerInvoiceCubit, ManageLogisticCustomerInvoiceState, bool>(
              selector: (state) {
                return !state.isPure && state.isValid && (state.attachment.hasValue || state.attachmentFile.hasValue);
              },
              builder: (context, isValid) {
                return ElevatedButton(
                  style: ElevatedButtonPrimaryStyle(context),
                  onPressed: isValid ? () => context.read<ManageLogisticCustomerInvoiceCubit>().save() : null,
                  child: Text(isEdit ? localizations.saveButtonLabel : localizations.createButtonLabel),
                );
              },
            ),
          ],
        ),
      ),
      body: const _ManageLogisticCustomerInvoiceForm(),
    );
  }
}

class _ManageLogisticCustomerInvoiceForm extends StatefulWidget {
  const _ManageLogisticCustomerInvoiceForm();

  @override
  State<_ManageLogisticCustomerInvoiceForm> createState() => _ManageLogisticCustomerInvoiceFormState();
}

class _ManageLogisticCustomerInvoiceFormState extends State<_ManageLogisticCustomerInvoiceForm> {
  late final TextEditingController _dateController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ManageLogisticCustomerInvoiceCubit>().state;
    _dateController = TextEditingController(text: state.dateInput.value?.toLocalString(AppConstants.localDateFormat));
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final now = DateTime.now();
    final firstDate = now.subtract(const Duration(days: 365));
    final lastDate = now.add(const Duration(days: 365));
    final selectedDate = context.read<ManageLogisticCustomerInvoiceCubit>().state.dateInput.value;
    final result = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (result != null && mounted) {
      context.read<ManageLogisticCustomerInvoiceCubit>().onDateChanged(result);
      _dateController.text = result.toLocalString(AppConstants.localDateFormat);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      final types = context.select<ManageLogisticCustomerInvoiceCubit, List<CustomerInvoiceType>>(
                        (cubit) => cubit.state.formData.data?.type ?? [],
                      );
                      final typeInput = context
                          .select<ManageLogisticCustomerInvoiceCubit, LogisticCustomerInvoiceTypeInput>(
                            (cubit) => cubit.state.typeInput,
                          );

                      return DropdownButtonFormField<int>(
                        value: types.isEmpty ? null : typeInput.value,
                        items: List.generate(types.length, (index) {
                          final type = types[index];
                          return DropdownMenuItem(value: type.id, child: Text(type.name));
                        }),
                        onChanged: (value) {
                          if (value != null) {
                            context.read<ManageLogisticCustomerInvoiceCubit>().onTypeChanged(value);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: localizations.selectTypeFieldHint,
                          labelText: localizations.typeFieldLabel,
                          errorText: switch (typeInput.displayError) {
                            LogisticCustomerInvoiceTypeInputError.required => localizations.errorTypeRequired,
                            null => null,
                          },
                        ),
                      );
                    },
                  ),
                  BlocSelector<
                    ManageLogisticCustomerInvoiceCubit,
                    ManageLogisticCustomerInvoiceState,
                    InvoiceDateInput
                  >(
                    selector: (state) => state.dateInput,
                    builder: (context, dateInput) {
                      return TextFormField(
                        controller: _dateController,
                        readOnly: true,
                        onTap: _chooseDate,
                        decoration: InputDecoration(
                          hintText: localizations.dateFieldHint,
                          labelText: localizations.dateFieldLabel,
                          errorText: switch (dateInput.displayError) {
                            InvoiceDateInputError.required => localizations.errorDateRequired,
                            null => null,
                          },
                          suffixIcon: IconButton(onPressed: _chooseDate, icon: const SvgIcon(SvgIcons.calendar)),
                        ),
                      );
                    },
                  ),
                  Builder(
                    builder: (context) {
                      return FileInputField(
                        attachment: context.select<ManageLogisticCustomerInvoiceCubit, FileAttachment?>(
                          (cubit) => cubit.state.attachment.value,
                        ),
                        file: context.select<ManageLogisticCustomerInvoiceCubit, XFile?>(
                          (cubit) => cubit.state.attachmentFile.value,
                        ),
                        onSelectFile: () => context.read<ManageLogisticCustomerInvoiceCubit>().onSelectAttachment(),
                        onRemoveFile: () => context.read<ManageLogisticCustomerInvoiceCubit>().onRemoveAttachment(),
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
