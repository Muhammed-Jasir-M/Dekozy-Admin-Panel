import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../../utils/constants/colors.dart';

/// Custom PaginatedDataTable widget with hairline borders, row hover states, and clean sorting.
class APaginatedDataTable extends StatefulWidget {
  const APaginatedDataTable({
    super.key,
    required this.columns,
    required this.source,
    this.rowsPerPage = 10,
    this.tableHeight = 760,
    this.onPageChanged,
    this.sortColumnIndex,
    this.dataRowHeight = 60,
    this.sortAscending = true,
    this.minWidth = 1000,
  });

  final bool sortAscending;
  final int? sortColumnIndex;
  final int rowsPerPage;
  final DataTableSource source;
  final List<DataColumn> columns;
  final Function(int)? onPageChanged;
  final double dataRowHeight;
  final double tableHeight;
  final double? minWidth;

  @override
  State<APaginatedDataTable> createState() => _APaginatedDataTableState();
}

class _APaginatedDataTableState extends State<APaginatedDataTable> {
  late int _rowsPerPage;

  @override
  void initState() {
    super.initState();
    _rowsPerPage = widget.rowsPerPage;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.tableHeight,
      child: Theme(
        data: Theme.of(context).copyWith(
          cardTheme: const CardThemeData(color: AColors.white, elevation: 0),
          dataTableTheme: DataTableThemeData(
            dataRowColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return AColors.primarySoft;
              }
              if (states.contains(WidgetState.hovered)) {
                return AColors.lightGrey;
              }
              return AColors.white;
            }),
          ),
        ),
        child: PaginatedDataTable2(
          source: widget.source,
          columns: widget.columns,
          columnSpacing: 16,
          minWidth: widget.minWidth,
          dividerThickness: 1,
          horizontalMargin: 16,
          rowsPerPage: _rowsPerPage,
          dataRowHeight: widget.dataRowHeight,
          showCheckboxColumn: true,
          showFirstLastButtons: true,
          onPageChanged: widget.onPageChanged,
          renderEmptyRowsInTheEnd: false,
          onRowsPerPageChanged: (noOfRows) {
            if (noOfRows != null) {
              setState(() => _rowsPerPage = noOfRows);
            }
          },
          headingTextStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AColors.textSecondary,
          ),
          dataTextStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontFamilyFallback: ['Roboto', 'Noto Sans', 'Arial', 'sans-serif'],
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: AColors.textPrimary,
          ),
          headingRowColor: WidgetStateProperty.resolveWith(
            (states) => AColors.light,
          ),
          headingRowDecoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AColors.borderPrimary),
              bottom: BorderSide(color: AColors.borderPrimary),
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(8),
              topRight: Radius.circular(8),
            ),
          ),
          empty: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AColors.softGrey,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AColors.borderPrimary),
                  ),
                  child: const Icon(
                    Iconsax.box_1,
                    size: 22,
                    color: AColors.darkGrey,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'No matching records',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          sortColumnIndex: widget.sortColumnIndex,
          sortAscending: widget.sortAscending,
          sortArrowBuilder: (bool ascending, bool sorted) {
            if (sorted) {
              return Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  ascending
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded,
                  size: 14,
                  color: AColors.primary,
                ),
              );
            }
            return const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Icon(
                Icons.unfold_more_rounded,
                size: 14,
                color: AColors.darkGrey,
              ),
            );
          },
        ),
      ),
    );
  }
}
