import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:melegush/src/utils/utils.dart';

import '../components.dart';

enum SortOrder { asc, desc, none }

class PaginationDataColumn extends Equatable {
  const PaginationDataColumn({required this.label, this.maxWidth, this.hasCopyOption = false});

  final String label;
  final double? maxWidth;
  final bool hasCopyOption;

  @override
  List<Object?> get props => [label, maxWidth, hasCopyOption];
}

class PaginationDataRow extends Equatable {
  const PaginationDataRow({required this.children});

  final List<PaginationDataCell> children;

  @override
  List<Object?> get props => [children];
}

class PaginationDataCell extends Equatable {
  const PaginationDataCell({this.label, this.child}) : assert(child == null || label == null);

  final String? label;
  final Widget? child;

  @override
  List<Object?> get props => [label, child];
}

class PaginationDataTable extends StatefulWidget {
  const PaginationDataTable({
    super.key,
    required this.loading,
    required this.columns,
    required this.rows,
    this.minRowHeight,
    this.maxRowHeight,
  }) : assert(columns.length > 0);

  final bool loading;
  final List<PaginationDataColumn> columns;
  final List<PaginationDataRow> rows;
  final double? minRowHeight;
  final double? maxRowHeight;

  @override
  State<PaginationDataTable> createState() => _PaginationDataTableState();
}

class _PaginationDataTableState extends State<PaginationDataTable> {
  late final ScrollController _horizontalScrollController;
  late final ScrollController _verticalScrollController;

  @override
  void initState() {
    super.initState();
    _horizontalScrollController = ScrollController();
    _verticalScrollController = ScrollController();
  }

  @override
  void didUpdateWidget(covariant PaginationDataTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.loading != widget.loading) {
      _resetScrollController();
    }
  }

  @override
  void dispose() {
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  void _resetScrollController() {
    _horizontalScrollController.position.jumpTo(0);
    _verticalScrollController.position.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;

    Map<int, PaginationDataColumn> columns = {};
    List<DataColumn> effectiveColumns = [];
    List<DataRow> effectiveRows = [];

    for (int columnIndex = 0; columnIndex < widget.columns.length; columnIndex++) {
      final column = widget.columns[columnIndex];
      columns[columnIndex] = column;

      Widget child = Text(column.label, softWrap: true);

      if (column.maxWidth != null) {
        child = ConstrainedBox(constraints: BoxConstraints(maxWidth: column.maxWidth!), child: child);
      }

      effectiveColumns.add(DataColumn(label: child));
    }

    for (int rowIndex = 0; rowIndex < widget.rows.length; rowIndex++) {
      final row = widget.rows[rowIndex];

      final children = List.generate(row.children.length, (cellIndex) {
        final columnInfo = columns[cellIndex];

        final cell = row.children[cellIndex];
        double? maxWidth = columnInfo?.maxWidth;

        Widget effectiveChild;
        if (cell.child != null) {
          effectiveChild = cell.child!;
        } else if (columnInfo?.hasCopyOption ?? false) {
          effectiveChild = Row(
            children: [
              Expanded(child: SelectableText(cell.label ?? '-')),
              /*const Gap(Spacing.small),
                IconButton(
                  style: IconButton.styleFrom(
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    shape: const RoundedRectangleBorder(borderRadius: ShapeBorderRadius.small),
                  ),
                  onPressed: () => Clipboard.setData(ClipboardData(text: cell.label ?? '')),
                  constraints: BoxConstraints.tight(const Size.square(32)),
                  padding: const EdgeInsets.all(Spacing.xSmall),
                  iconSize: 20,
                  icon: const SvgIcon(SvgIcons.copy),
                ),*/
            ],
          );
        } else {
          effectiveChild = SelectableText(cell.label ?? '');
        }

        if (maxWidth != null) {
          effectiveChild = ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: effectiveChild);
        }

        return DataCell(effectiveChild);
      });

      effectiveRows.add(DataRow(cells: children));
    }

    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.outline)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            controller: _horizontalScrollController,
            scrollDirection: Axis.horizontal,
            physics: const ClampingScrollPhysics(),
            primary: false,
            child: SingleChildScrollView(
              controller: _verticalScrollController,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    child: DataTable(
                      headingRowColor: WidgetStatePropertyAll(colorScheme.surfaceContainerHighest),
                      headingTextStyle: textTheme.titleMedium,
                      dataTextStyle: textTheme.bodyMedium,
                      columnSpacing: Spacing.normal,
                      dataRowMinHeight: widget.minRowHeight,
                      dataRowMaxHeight: widget.maxRowHeight,
                      columns: effectiveColumns,
                      rows: effectiveRows,
                    ),
                  ),
                  if (effectiveRows.isEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 640),
                      child: Visibility(
                        visible: widget.loading,
                        replacement: const Center(child: Text('No Data Found!')),
                        child: const LoadingIndicator(),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
