import 'package:adaptive_layout/adaptive_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:melegush/src/localization/localization.dart';
import 'package:melegush/src/presentation/resources/assets.dart';
import 'package:melegush/src/utils/utils.dart';
import 'package:ui_components/ui_components.dart';

import '../components.dart';

enum SortOrder { asc, desc, none }

class PaginationDataColumn extends Equatable {
  const PaginationDataColumn({required this.label, this.minWidth, this.maxWidth, this.hasCopyOption = false});

  final String label;
  final double? minWidth;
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
  const PaginationDataCell({this.label, this.child, this.onPressed}) : assert(child == null || label == null);

  final String? label;
  final Widget? child;
  final VoidCallback? onPressed;

  @override
  List<Object?> get props => [label, child, onPressed];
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

  @override
  void initState() {
    super.initState();
    _horizontalScrollController = ScrollController();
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
    super.dispose();
  }

  void _resetScrollController() {
    _horizontalScrollController.position.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = context.theme;
    final localizations = context.localizations;

    Map<int, PaginationDataColumn> columns = {};
    List<DataColumn> effectiveColumns = [];
    List<DataRow> effectiveRows = [];

    for (int columnIndex = 0; columnIndex < widget.columns.length; columnIndex++) {
      final column = widget.columns[columnIndex];
      columns[columnIndex] = column;

      effectiveColumns.add(
        DataColumn(
          label: ConstrainedBox(
            constraints: BoxConstraints(minWidth: column.minWidth ?? 0, maxWidth: column.maxWidth ?? 160),
            child: Text(column.label, softWrap: true),
          ),
        ),
      );
    }

    for (int rowIndex = 0; rowIndex < widget.rows.length; rowIndex++) {
      final row = widget.rows[rowIndex];

      final children = List.generate(row.children.length, (cellIndex) {
        final columnInfo = columns[cellIndex];

        final cell = row.children[cellIndex];

        Widget effectiveChild;
        if (cell.child != null) {
          effectiveChild = cell.child!;
        } else if (columnInfo?.hasCopyOption ?? false) {
          effectiveChild = Row(
            spacing: Spacing.small,
            children: [
              Expanded(child: SelectableText(cell.label ?? '-')),
              IconButton(
                style: IconButton.styleFrom(
                  foregroundColor: colorScheme.onSurfaceVariant,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: const RoundedRectangleBorder(borderRadius: ShapeBorderRadius.small),
                ),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: cell.label ?? ''));
                  showGeneralMessage(context: context, content: localizations.copiedToClipboardMessage);
                },
                constraints: BoxConstraints.tight(const Size.square(40)),
                padding: const EdgeInsets.all(Spacing.xSmall),
                iconSize: 20,
                icon: const SvgIcon(SvgIcons.copy),
              ),
            ],
          );
        } else {
          effectiveChild = SelectableText(cell.label ?? '-', onTap: cell.onPressed);
        }

        effectiveChild = ConstrainedBox(
          constraints: BoxConstraints(minWidth: columnInfo?.minWidth ?? 0, maxWidth: columnInfo?.maxWidth ?? 160),
          child: effectiveChild,
        );

        if (cell.onPressed != null) {
          effectiveChild = InkWell(onTap: cell.onPressed, child: Center(child: effectiveChild));
        }

        return DataCell(effectiveChild);
      });

      effectiveRows.add(DataRow(cells: children));
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AdaptiveLayoutBreakpoints.expanded),
      child: Card(
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        color: colorScheme.surfaceContainerLowest,
        shape: Shapes.medium.copyWith(side: BorderSide(color: colorScheme.outline)),
        child: ScrollConfiguration(
          behavior: const _DataTableScrollBehavior(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const ClampingScrollPhysics(parent: RangeMaintainingScrollPhysics()),
                controller: _horizontalScrollController,
                scrollDirection: Axis.horizontal,
                primary: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(minWidth: constraints.maxWidth),
                      child: DataTable(
                        headingTextStyle: textTheme.titleMedium?.copyWith(color: colorScheme.onPrimaryContainer),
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
                        constraints: const BoxConstraints(minHeight: 480),
                        child: Visibility(
                          visible: widget.loading,
                          replacement: Center(child: Text(localizations.noDataFoundMessage)),
                          child: const LoadingIndicator(),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DataTableScrollBehavior extends ScrollBehavior {
  const _DataTableScrollBehavior();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) {
    return child;
  }
}
