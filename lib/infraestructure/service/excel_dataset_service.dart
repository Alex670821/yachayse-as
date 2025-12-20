import 'package:excel/excel.dart' as excel;
import 'package:flutter/services.dart';
import 'package:yachaysenas/infraestructure/service/sign_movement.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/painting.dart' as painting;

class SignData {
  final List<SignMovement> movements;
  final String imagePath;
  final String? secuenciaJson;

  SignData({
    required this.movements,
    required this.imagePath,
    this.secuenciaJson,
  });
}

class ExcelDatasetService {
  late Map<String, SignData> _signs = {};
  late List<String> _servoHeaders = [];

  final Map<int, Map<String, dynamic>> _servoConfig = {
    1: {'description': 'Pulgar A (arriba)', 'min': 15, 'max': 135},
    2: {'description': 'Anular A (arriba)', 'min': 24, 'max': 144},
    3: {'description': 'Medio A (arriba)', 'min': 24, 'max': 144},
    4: {'description': 'Índice A (arriba)', 'min': 32, 'max': 142},
    5: {'description': 'Meñique A (arriba)', 'min': 65, 'max': 130},
    6: {'description': 'Índice B (abajo)', 'min': 50, 'max': 130},
    7: {'description': 'Medio B (abajo)', 'min': 52, 'max': 120},
    8: {'description': 'Anular B (abajo)', 'min': 40, 'max': 145},
    9: {'description': 'Meñique B (abajo)', 'min': 50, 'max': 135},
    10: {'description': 'Pulgar B (abajo)', 'min': 70, 'max': 130},
    11: {'description': 'Pulgar C (más abajo)', 'min': 24, 'max': 140},
    12: {'description': 'Codo', 'min': 56, 'max': 126},
    13: {'description': 'Rotación', 'min': 64, 'max': 112},
    14: {'description': 'Muñeca', 'min': 70, 'max': 126},
    15: {'description': 'Servo 15 (fijo)', 'min': 90, 'max': 90},
  };

  Future<void> loadExcelDataset() async {
    try {
      final data = await rootBundle.load('assets/abecedario.xlsx');
      final bytes = data.buffer.asUint8List();
      final excelFile = excel.Excel.decodeBytes(bytes);

      final sheet = excelFile.tables[excelFile.tables.keys.first];
      if (sheet == null) {
        throw Exception("No se encontró la hoja en el archivo Excel");
      }

      final rows = sheet.rows;
      if (rows.length < 2) {
        throw Exception("El archivo Excel no tiene suficientes filas");
      }

      _servoHeaders =
          List.generate(15, (index) => _servoConfig[index + 1]!['description']);
      print('Mapeo de servos:');
      _servoConfig.forEach((servoId, config) {
        print(
            'Servo $servoId: ${config['description']} (Min: ${config['min']}°, Max: ${config['max']}°)');
      });

      _signs.clear();
      for (var rowIndex = 1; rowIndex < rows.length; rowIndex++) {
        final row = rows[rowIndex];
        if (row == null || row.isEmpty || row[0]?.value == null) continue;

        final item =
            row[0]!.value.toString().toUpperCase(); // Letras o palabras
        final movements = <SignMovement>[];

        for (int colIndex = 1; colIndex <= 15; colIndex++) {
          final cell = row.length > colIndex ? row[colIndex] : null;
          var angle = _parseAngle(cell?.value);
          if (colIndex <= 14) {
            angle = _restrictAngle(colIndex, angle);
          } else {
            angle = 90; // Servo 15 fijo a 90°
          }
          movements.add(SignMovement(
            servoId: colIndex,
            angle: angle,
            description: _servoHeaders[colIndex - 1],
          ));
        }

        // Extraer el path de la imagen (columna 17, índice 16 en la fila)
        final imagePathCell = row.length > 16 ? row[16] : null;
        final imagePath =
            imagePathCell?.value?.toString() ?? 'assets/images/default.png';

        // Extraer la secuencia JSON (columna 18, índice 17 en la fila)
        final secuenciaCell = row.length > 17 ? row[17] : null;
        final secuenciaJson = secuenciaCell?.value?.toString();

        print('Item $item - ImagePath: $imagePath');

        _signs[item] = SignData(
          movements: movements,
          imagePath: imagePath,
          secuenciaJson: secuenciaJson,
        );
        print(
            'Item $item: ${movements.map((m) => '${m.description}: ${m.angle}°').toList()}');
      }
      print('Items cargados: ${_signs.keys.toList()}');
    } catch (e) {
      print('Error cargando dataset: $e');
      throw Exception('Error al cargar el dataset: $e');
    }
  }

  int _parseAngle(dynamic value) {
    if (value == null || value.toString().toLowerCase() == 'nan') return 0;
    if (value is excel.IntCellValue) return value.value;
    if (value is excel.DoubleCellValue) return value.value.round();
    if (value is excel.TextCellValue) {
      final raw = value.value;

      // Imprime el tipo para depuración
      print('[_parseAngle] raw.runtimeType: ${raw.runtimeType} | raw: $raw');

      // Siempre convierte a String antes de usar .trim(), así no hay error de tipo
      String cleaned = raw.toString().trim();

      print('[_parseAngle] cleaned: "$cleaned"');

      final regex = RegExp(r'^(min|max)\s*(\d+)$', caseSensitive: false);
      final match = regex.firstMatch(cleaned);
      if (match != null) return int.tryParse(match.group(2)!) ?? 0;
      return int.tryParse(cleaned) ?? 0;
    }
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) {
      final cleaned = value.trim();
      final regex = RegExp(r'^(min|max)\s*(\d+)$', caseSensitive: false);
      final match = regex.firstMatch(cleaned);
      if (match != null) return int.tryParse(match.group(2)!) ?? 0;
      return int.tryParse(cleaned) ?? 0;
    }
    return 0;
  }

  int _restrictAngle(int servoId, int angle) {
    final config = _servoConfig[servoId];
    if (config == null) return angle;
    final min = config['min'] as int;
    final max = config['max'] as int;
    if (angle < min) {
      print(
          'Ajuste inicial - Servo $servoId (${config['description']}): $angle° -> $min° (mínimo)');
      return min;
    }
    if (angle > max) {
      print(
          'Ajuste inicial - Servo $servoId (${config['description']}): $angle° -> $max° (máximo)');
      return max;
    }
    return angle;
  }

  SignData? getSignForItem(String item) {
    String searchKey = item.toUpperCase();
    print('DEBUG - Buscando palabra: "$item" -> convertida a: "$searchKey"');
    print('DEBUG - Palabras disponibles: ${_signs.keys.toList()}');

    SignData? result = _signs[searchKey];
    if (result != null) {
      print('DEBUG - ¡Palabra encontrada! Imagen: ${result.imagePath}');
    } else {
      print('DEBUG - Palabra NO encontrada en el dataset');
    }
    return result;
  }

  Map<String, SignData> getAllSigns() => _signs;
  List<String> getServoHeaders() => _servoHeaders;

  // --------- NUEVA FUNCIONALIDAD: Guardar gesto y secuencia en Excel ----------
  Future<void> saveGestureToExcel(String palabra, List<int> angles,
      {String? secuenciaJson}) async {
    final dir = await getApplicationDocumentsDirectory();
    final filePath = '${dir.path}/abecedario.xlsx';
    print('[saveGestureToExcel] Usando archivo: $filePath');
    final file = File(filePath);
    excel.Excel excelFile;
    if (await file.exists()) {
      final bytes = await file.readAsBytes();
      print('[saveGestureToExcel] Archivo EXISTENTE encontrado.');
      excelFile = excel.Excel.decodeBytes(bytes);
    } else {
      print('[saveGestureToExcel] Archivo NO existe, copiando de assets.');
      final data = await rootBundle.load('assets/abecedario.xlsx');
      final bytes = data.buffer.asUint8List();
      await file.writeAsBytes(bytes);
      excelFile = excel.Excel.decodeBytes(bytes);
    }

    final String sheetName = excelFile.tables.keys.first;
    final excel.Sheet sheet = excelFile.tables[sheetName]!;

    // Busca si ya existe la palabra
    int? targetRow;
    for (var rowIdx = 1; rowIdx < sheet.maxRows; rowIdx++) {
      final cell = sheet.cell(
          excel.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: rowIdx));
      print(
          '[saveGestureToExcel] Fila $rowIdx, palabra encontrada: ${cell.value}');
      if (cell.value?.toString().toUpperCase() == palabra.toUpperCase()) {
        print(
            '[saveGestureToExcel] Palabra "$palabra" YA EXISTE en fila $rowIdx. Sobrescribiendo.');
        targetRow = rowIdx;
        break;
      }
    }
    targetRow ??= sheet.maxRows;
    print(
        '[saveGestureToExcel] Guardando palabra "$palabra" en fila $targetRow');

    // Escribe la palabra (usa TextCellValue)
    sheet
        .cell(excel.CellIndex.indexByColumnRow(
            columnIndex: 0, rowIndex: targetRow))
        .value = excel.TextCellValue(palabra);

    // Escribe los ángulos (usa IntCellValue)
    for (int i = 0; i < angles.length; i++) {
      sheet
          .cell(excel.CellIndex.indexByColumnRow(
              columnIndex: i + 1, rowIndex: targetRow))
          .value = excel.IntCellValue(angles[i]);
      print(
          '[saveGestureToExcel] servo${i + 1} (columna ${i + 1}): ${angles[i]}');
    }

    // Secuencia en columna 18 (índice 17, columna R)
    if (secuenciaJson != null && secuenciaJson.trim().isNotEmpty) {
      sheet
          .cell(excel.CellIndex.indexByColumnRow(
              columnIndex: 17, rowIndex: targetRow)) // 17 = columna R
          .value = excel.TextCellValue(secuenciaJson);
      print(
          '[saveGestureToExcel] Secuencia JSON guardada en columna 18 (R): $secuenciaJson');
    }

    final bytesSaved = excelFile.encode();
    if (bytesSaved != null) {
      await file.writeAsBytes(bytesSaved);
      print('[saveGestureToExcel] ¡Archivo guardado correctamente!');
    } else {
      print('[saveGestureToExcel] ERROR: No se pudo codificar el Excel.');
    }
  }
}
