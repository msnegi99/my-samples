

import 'package:flutter/material.dart';

class RubricCellData {
  final String content;
  final bool isHeader;

  RubricCellData({required this.content, this.isHeader = false});
}

class CustomRubricTable extends StatelessWidget {
  final List<List<RubricCellData>> tableData; 
  final Color dividerColor;
  final Color headerBackgroundColor;
  final Color cellBackgroundColor;
  final TextStyle defaultTextStyle;
  final double rowPaddingVertical;

  const CustomRubricTable({
    super.key,
    required this.tableData,
    this.dividerColor = Colors.grey,
    this.headerBackgroundColor = const Color(0xFFF0F0F0),
    this.cellBackgroundColor = Colors.white,
    this.defaultTextStyle = const TextStyle(fontSize: 14, color: Colors.black87),
    this.rowPaddingVertical = 12.0,
  });

  
  TextStyle _getTextStyle(RubricCellData data, int rowIndex) {
    bool isFirstColumn = data.isHeader && rowIndex > 0;
    bool isTopHeader = rowIndex == 0;
    
    
    return defaultTextStyle.copyWith(
      fontWeight: isTopHeader || isFirstColumn ? FontWeight.bold : FontWeight.normal,
      color: isTopHeader ? Colors.black : defaultTextStyle.color,
      fontSize: defaultTextStyle.fontSize! * (isTopHeader ? 1.1 : 1.0),
    );
  }

  
  Widget _buildCell(RubricCellData data, int rowIndex, int colIndex) {
    bool isTopHeader = rowIndex == 0;
    bool isFirstColumn = colIndex == 0;
    
    
    final Color cellBgColor = isTopHeader || isFirstColumn
        ? headerBackgroundColor
        : cellBackgroundColor;

    return Expanded(
      flex: isFirstColumn ? 3 : 2, 
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 8.0,
          vertical: rowPaddingVertical,
        ),
        decoration: BoxDecoration(
          color: cellBgColor,
        ),
        child: Center(
          child: Text(
            data.content,
            style: _getTextStyle(data, rowIndex),
            textAlign: isFirstColumn ? TextAlign.left : TextAlign.center,
          ),
        ),
      ),
    );
  }

  
  @override
  Widget build(BuildContext context) {
    if (tableData.isEmpty || tableData.first.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        child: const Text('Table data is empty.', style: TextStyle(color: Colors.red)),
      );
    }
    
    
    return Container(
      constraints: const BoxConstraints(maxWidth: 1200),
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        border: Border.all(color: dividerColor, width: 1.0),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: tableData.asMap().entries.map((rowEntry) {
          final rowIndex = rowEntry.key;
          final rowData = rowEntry.value;

          
          Widget tableRow = IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rowData.asMap().entries.map((colEntry) {
                final colIndex = colEntry.key;
                final cellData = colEntry.value;
                
                
                Widget cell = _buildCell(cellData, rowIndex, colIndex);
                
                
                return Expanded(
                  flex: colIndex == 0 ? 3 : 2,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        right: colIndex < rowData.length - 1 
                            ? BorderSide(color: dividerColor, width: 1.0) 
                            : BorderSide.none,
                      ),
                    ),
                    child: cell,
                  ),
                );
              }).toList(),
            ),
          );

          
          return Column(
            children: [
              tableRow,
              if (rowIndex < tableData.length - 1) 
                Divider(height: 1.0, thickness: 1.0, color: dividerColor),
            ],
          );
        }).toList(),
      ),
    );
  }
}



