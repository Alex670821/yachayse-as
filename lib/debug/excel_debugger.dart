import 'package:excel/excel.dart' as excel;
import 'package:flutter/services.dart';

class ExcelDebugger {
  static Future<void> debugExcel() async {
    try {
      final data = await rootBundle.load('assets/abecedario.xlsx');
      final bytes = data.buffer.asUint8List();
      final excelFile = excel.Excel.decodeBytes(bytes);

      final sheet = excelFile.tables[excelFile.tables.keys.first];
      if (sheet == null) {
        print('No se encontró la hoja en el archivo Excel');
        return;
      }

      final rows = sheet.rows;
      print('DEBUG EXCEL - Total de filas: ${rows.length}');

      for (var rowIndex = 1; rowIndex < rows.length; rowIndex++) {
        final row = rows[rowIndex];
        if (row == null || row.isEmpty || row[0]?.value == null) continue;

        final item = row[0]!.value.toString().toUpperCase();
        final imagePathCell = row.length > 16 ? row[16] : null;
        final imagePath = imagePathCell?.value?.toString() ?? '';

        print('DEBUG - Fila $rowIndex:');
        print('  Item: $item');
        print('  ImagePath raw: ${imagePathCell?.value}');
        print('  ImagePath string: $imagePath');
        print('  Row length: ${row.length}');
        print('  ---');

        if (rowIndex > 10) break; // Solo los primeros 10 para debug
      }
    } catch (e) {
      print('Error debugging Excel: $e');
    }
  }
}
