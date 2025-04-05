import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/utils/utils.dart';

class CustomerFinanceView extends StatelessWidget {
  const CustomerFinanceView({super.key, required this.data, required this.currency});

  final List<CustomerFinance> data;
  final PrimaryCurrency currency;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final languageCode = context.locale.languageCode;

    return Card(
      color: colorScheme.surfaceContainer,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            titleTextStyle: textTheme.titleLarge,
            title: const Text('Customer Finances'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.medium, Spacing.none, Spacing.medium, Spacing.medium),
            child: PaginationDataTable(
              loading: false,
              maxRowHeight: 48,
              minRowHeight: 48,
              columns: [
                const PaginationDataColumn(label: 'Customer', maxWidth: 120),
                const PaginationDataColumn(label: 'Total Amount', maxWidth: 120),
                const PaginationDataColumn(label: 'Paid', maxWidth: 120),
                const PaginationDataColumn(label: 'Balance', maxWidth: 120),
              ],
              rows: List.generate(data.length, (index) {
                final financeData = data[index];

                return PaginationDataRow(
                  children: [
                    PaginationDataCell(label: financeData.fullName),
                    PaginationDataCell(
                      label: '${financeData.totalUnpaidInvoiceAmount.toStringAsFixed(2)} ${currency.code}',
                    ),
                    PaginationDataCell(
                      label: '${financeData.totalPaidInvoiceAmount.toStringAsFixed(2)} ${currency.code}',
                    ),
                    PaginationDataCell(label: '${financeData.balance.toStringAsFixed(2)} ${currency.code}'),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
