import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/data/data.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/components/components.dart';
import 'package:melegush/src/presentation/resources/resources.dart';
import 'package:melegush/src/utils/utils.dart';

class MyFinanceView extends StatelessWidget {
  const MyFinanceView({super.key, required this.data, required this.currency});

  final CustomerFinance data;
  final CurrencyData currency;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme, :statusColor) = context.theme;
    final localizations = context.localizations;

    return Card(
      color: colorScheme.surfaceContainer,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
            titleTextStyle: textTheme.titleLarge,
            title: Text(localizations.myFinancesTitle),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Spacing.medium, Spacing.none, Spacing.medium, Spacing.medium),
            child: PaginationDataTable(
              loading: false,
              maxRowHeight: 48,
              minRowHeight: 48,
              columns: [
                PaginationDataColumn(label: localizations.nameColumnLabel, maxWidth: 120),
                PaginationDataColumn(label: localizations.amountColumnLabel, maxWidth: 120),
              ],
              rows: [
                PaginationDataRow(
                  children: [
                    PaginationDataCell(label: localizations.totalAmountColumnLabel),
                    PaginationDataCell(
                      child: Text(
                        '${data.totalUnpaidInvoiceAmount.toStringAsFixed(2)} ${currency.code}',
                        style: TextStyle(color: statusColor.pending, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                PaginationDataRow(
                  children: [
                    PaginationDataCell(label: localizations.paidColumnLabel),
                    PaginationDataCell(
                      child: Text(
                        '${data.totalPaidInvoiceAmount.toStringAsFixed(2)} ${currency.code}',
                        style: TextStyle(color: colorScheme.secondary, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                PaginationDataRow(
                  children: [
                    PaginationDataCell(label: localizations.balanceColumnLabel),
                    PaginationDataCell(
                      child: Text(
                        '${data.balance.toStringAsFixed(2)} ${currency.code}',
                        style: TextStyle(color: colorScheme.error, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
