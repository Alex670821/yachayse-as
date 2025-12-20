import 'package:flutter/material.dart';
import 'package:excel/excel.dart' as excel;
import 'package:flutter/services.dart';

class ExcelAnalyzerScreen extends StatefulWidget {
  const ExcelAnalyzerScreen({Key? key}) : super(key: key);

  @override
  State<ExcelAnalyzerScreen> createState() => _ExcelAnalyzerScreenState();
}

class _ExcelAnalyzerScreenState extends State<ExcelAnalyzerScreen> {
  List<Map<String, dynamic>> _excelData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _analyzeExcel();
  }

  Future<void> _analyzeExcel() async {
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
      print('ANÁLISIS EXCEL - Total de filas: ${rows.length}');

      List<Map<String, dynamic>> excelRows = [];

      for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) {
        final row = rows[rowIndex];
        if (row == null || row.isEmpty) continue;

        Map<String, dynamic> rowData = {
          'rowIndex': rowIndex,
          'item': row.isNotEmpty && row[0]?.value != null
              ? row[0]!.value.toString()
              : '',
          'imagePathRaw': row.length > 16 && row[16]?.value != null
              ? row[16]!.value.toString()
              : '',
          'rowLength': row.length,
          'allColumns': []
        };

        // Capturar todas las columnas para debug
        for (int i = 0; i < row.length && i < 20; i++) {
          rowData['allColumns'].add({
            'col': i,
            'value': row[i]?.value?.toString() ?? 'null',
            'type': row[i]?.value.runtimeType.toString() ?? 'null'
          });
        }

        excelRows.add(rowData);

        if (rowIndex < 10) {
          // Solo imprimir las primeras 10 para debug
          print('Fila $rowIndex:');
          print('  Item: ${rowData['item']}');
          print('  ImagePath: ${rowData['imagePathRaw']}');
          print('  Columnas: ${rowData['rowLength']}');
        }
      }

      setState(() {
        _excelData = excelRows;
        _isLoading = false;
      });
    } catch (e) {
      print('Error analizando Excel: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Análisis Excel'),
        backgroundColor: Colors.red[800],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _excelData.length,
              itemBuilder: (context, index) {
                final row = _excelData[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fila ${row['rowIndex']}: ${row['item']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text('Imagen: ${row['imagePathRaw']}'),
                        Text('Columnas: ${row['rowLength']}'),
                        const SizedBox(height: 8),
                        if (row['allColumns'].isNotEmpty)
                          ExpansionTile(
                            title: const Text('Ver todas las columnas'),
                            children: [
                              ...row['allColumns']
                                  .map<Widget>((col) => Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 4),
                                        child: Text(
                                            'Col ${col['col']}: ${col['value']} (${col['type']})'),
                                      ))
                                  .toList(),
                            ],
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
