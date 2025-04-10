import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:pdfx/pdfx.dart';
import 'package:ui_components/ui_components.dart';

import 'logic/customer_invoice_pdf_cubit.dart';

class FinanceCustomerInvoicePdfScreen extends StatelessWidget {
  const FinanceCustomerInvoicePdfScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return FinanceCustomerInvoicePdfCubit(id: id, financeRepository: RepositoryProvider.of(context))
          ..generateInvoicePdf();
      },
      child: const _FinanceCustomerInvoiceView(),
    );
  }
}

class _FinanceCustomerInvoiceView extends StatelessWidget {
  const _FinanceCustomerInvoiceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppToolbar(
        actions: [
          BlocSelector<FinanceCustomerInvoicePdfCubit, FinanceCustomerInvoicePdfState, bool>(
            selector: (state) => state.hasData,
            builder: (context, hasData) {
              return Visibility(
                visible: hasData,
                child: IconButton(
                  onPressed: () => context.read<FinanceCustomerInvoicePdfCubit>().sharePdf(),
                  icon: const SvgIcon(SvgIcons.share),
                ),
              );
            },
          ),
        ],
      ),
      body: const _InvoiceContentView(),
    );
  }
}

class _InvoiceContentView extends StatelessWidget {
  const _InvoiceContentView();

  @override
  Widget build(BuildContext context) {
    final data = context.select<FinanceCustomerInvoicePdfCubit, String?>((value) => value.state.data);
    if (data == null) {
      final bool loading = context.select<FinanceCustomerInvoicePdfCubit, bool>((value) => value.state.loading);
      if (loading) return const Center(child: LoadingIndicator());

      return SafeArea(
        minimum: const EdgeInsets.all(Spacing.xLarge),
        child: EmptyDataView(
          title: 'Unable to generate PDF',
          description: 'We couldn’t generate the PDF at the moment. Please try again later.',
          action: ElevatedButton(
            onPressed: () {
              context.read<FinanceCustomerInvoicePdfCubit>().generateInvoicePdf();
            },
            child: const Text('Retry'),
          ),
        ),
      );
    }

    return _InvoicePdfView(filePath: data);
  }
}

class _InvoicePdfView extends StatefulWidget {
  const _InvoicePdfView({required this.filePath});

  final String filePath;

  @override
  State<_InvoicePdfView> createState() => _InvoicePdfViewState();
}

class _InvoicePdfViewState extends State<_InvoicePdfView> {
  late final PdfController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PdfController(document: PdfDocument.openFile(widget.filePath));
  }

  @override
  Widget build(BuildContext context) {
    return PdfView(
      scrollDirection: Axis.vertical,
      controller: _controller,
      builders: PdfViewBuilders<DefaultBuilderOptions>(
        options: const DefaultBuilderOptions(),
        documentLoaderBuilder: (context) {
          return const Center(child: LoadingIndicator());
        },
      ),
    );
  }
}
