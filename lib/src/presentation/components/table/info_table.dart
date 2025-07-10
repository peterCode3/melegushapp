import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/utils/utils.dart';

class InfoTableRow extends Equatable {
  const InfoTableRow({required this.label, required this.child});

  final Widget label;
  final Widget child;

  @override
  List<Object?> get props => [label, child];
}

class InfoTable extends StatelessWidget {
  const InfoTable({super.key, required this.children, this.backgroundColor});

  final Color? backgroundColor;
  final List<InfoTableRow> children;

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    return Card(
      elevation: 0,
      color: backgroundColor,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Spacing.small),
        child: Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          defaultColumnWidth: const FixedColumnWidth(120),
          columnWidths: {
            0: const MinColumnWidth(FixedColumnWidth(120), FlexColumnWidth(1)),
            1: const FixedColumnWidth(16),
            2: const FlexColumnWidth(2),
          },
          children: List.generate(children.length, (index) {
            final InfoTableRow row = children[index];
            return TableRow(
              children: [
                _TableCell(
                  child: DefaultTextStyle.merge(style: textTheme.labelLarge, child: row.label),
                ),
                _TableCell(
                  child: DefaultTextStyle.merge(style: textTheme.labelLarge, child: const Text(':')),
                ),
                _TableCell(
                  child: DefaultTextStyle.merge(style: textTheme.bodyMedium, child: row.child),
                ),
              ],
            );
          }, growable: false),
        ),
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  const _TableCell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TableCell(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.medium, vertical: Spacing.small),
        alignment: AlignmentDirectional.centerStart,
        child: child,
      ),
    );
  }
}
