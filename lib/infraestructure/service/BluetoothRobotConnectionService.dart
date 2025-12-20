import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:yachaysenas/infraestructure/service/RobotConnectionService.dart';
import 'sign_movement.dart';

class BluetoothRobotConnectionService implements RobotConnectionService {
  final BluetoothDevice device;
  BluetoothConnection? _connection;
  bool _isConnected = false;

  BluetoothRobotConnectionService({required this.device});

  @override
  bool get isConnected => _isConnected;

  @override
  String get connectionName => device.name ?? device.address;

  @override
  Future<bool> connect() async {
    try {
      _connection = await BluetoothConnection.toAddress(device.address);
      _isConnected = true;
      print('Conexión Bluetooth establecida con éxito a ${device.address}');
      return true;
    } catch (e) {
      print('Error de conexión Bluetooth: $e');
      _isConnected = false;
      return false;
    }
  }

  @override
  Future<void> sendAllAnglesSimultaneous(List<SignMovement> movements) async {
    if (!_isConnected || _connection == null)
      throw Exception("No conectado por Bluetooth");
    if (movements.length != 15) throw Exception('Se requieren 15 ángulos');
    // Prepara el paquete: [201, a1, a2, ..., a15]
    final packet = Uint8List(16);
    packet[0] = 201; // Código de inicio de trama para simultáneo
    for (int i = 0; i < 15; i++) {
      final safeAngle = restrictAngle(i + 1, movements[i].angle);
      packet[i + 1] = safeAngle;
    }
    _connection!.output.add(packet);
    await _connection!.output.allSent;
    print(
        'Paquete enviado para mover todos los servos simultáneamente (Bluetooth)');
  }

  @override
  Future<void> disconnect() async {
    try {
      await _connection?.close();
      _isConnected = false;
      print('Desconexión Bluetooth completada');
    } catch (e) {
      print('Error al desconectar Bluetooth: $e');
    }
  }

  @override
  Future<void> executeSign(List<SignMovement> movements,
      {int speedMs = 10}) async {
    if (!_isConnected) throw Exception('No hay conexión Bluetooth');
    try {
      final orderedMovements = orderMovements(movements);
      for (var movement in orderedMovements) {
        final safeAngle = restrictAngle(movement.servoId, movement.angle);
        _connection!.output.add(Uint8List.fromList([200]));
        await Future.delayed(Duration(milliseconds: speedMs));
        _connection!.output
            .add(Uint8List.fromList([movement.servoId, safeAngle]));
        await _connection!.output.allSent;
        print(
            'Ejecutando seña: Servo ${movement.servoId} (${movement.description}) a $safeAngle° con velocidad $speedMs ms');
      }
      _connection!.output.add(Uint8List.fromList([200]));
      await Future.delayed(Duration(milliseconds: speedMs));
      _connection!.output.add(Uint8List.fromList([15, 90]));
      await _connection!.output.allSent;
      print('Ejecutando seña: Servo 15 a 90° con velocidad $speedMs ms');
      print('Seña completada para todos los servos');
    } catch (e) {
      print('Error ejecutando seña: $e');
      throw Exception('Error al enviar comandos al brazo: $e');
    }
  }

  @override
  Future<void> resetToInitial({int speedMs = 10}) async {
    if (!_isConnected) throw Exception('No hay conexión Bluetooth');
    try {
      for (int i = 1; i <= 14; i++) {
        final initialAngle = _getServoLimits()[i]!['initial']!;
        _connection!.output.add(Uint8List.fromList([200]));
        await Future.delayed(Duration(milliseconds: speedMs));
        _connection!.output.add(Uint8List.fromList([i, initialAngle]));
        await _connection!.output.allSent;
        print('Reset: Servo $i a $initialAngle° con velocidad $speedMs ms');
      }
      _connection!.output.add(Uint8List.fromList([200]));
      await Future.delayed(Duration(milliseconds: speedMs));
      _connection!.output.add(Uint8List.fromList([15, 90]));
      await _connection!.output.allSent;
      print('Reset: Servo 15 a 90° con velocidad $speedMs ms');
      print('Reset completado para todos los servos');
    } catch (e) {
      print('Error reseteando posición: $e');
      throw Exception('Error al resetear posición: $e');
    }
  }

  @override
  Future<void> sendCommand(int servoId, int angle, {int delayMs = 10}) async {
    if (!_isConnected || _connection == null)
      throw Exception("No conectado por Bluetooth");
    final safeAngle = restrictAngle(servoId, angle);
    try {
      _connection!.output.add(Uint8List.fromList([200]));
      await Future.delayed(Duration(milliseconds: delayMs));
      _connection!.output.add(Uint8List.fromList([servoId, safeAngle]));
      await _connection!.output.allSent;
      print(
          "Comando enviado: Servo $servoId a $safeAngle° con retraso $delayMs ms");
    } catch (e) {
      print("Error enviando comando: $e");
      throw Exception("Error al enviar comando al servo $servoId");
    }
  }

  // MEJORA: testServo permite ángulo de 0 a 180 sin restricción, para test/calibración
  @override
  Future<void> testServo(int servoId, double angle) async {
    if (!_isConnected || _connection == null)
      throw Exception("No conectado por Bluetooth");
    try {
      _connection!.output.add(Uint8List.fromList([200]));
      await Future.delayed(const Duration(milliseconds: 0));
      _connection!.output.add(Uint8List.fromList([servoId, angle.round()]));
      await _connection!.output.allSent;
      print("TEST: Servo $servoId a ${angle.round()}°");
    } catch (e) {
      print("Error en testServo: $e");
      throw Exception("Error testServo servo $servoId");
    }
  }

  @override
  int restrictAngle(int servoId, int angle) {
    final limits = _getServoLimits();
    if (!limits.containsKey(servoId)) return angle;
    final min = limits[servoId]!['min']!;
    final max = limits[servoId]!['max']!;
    if (angle < min) {
      print('Ángulo ajustado para Servo $servoId: $angle° -> $min° (mínimo)');
      return min;
    }
    if (angle > max) {
      print('Ángulo ajustado para Servo $servoId: $angle° -> $max° (máximo)');
      return max;
    }
    return angle;
  }

  @override
  Map<int, Map<String, int>> _getServoLimits() {
    return {
      1: {'min': 15, 'max': 135, 'initial': 135},
      2: {'min': 24, 'max': 144, 'initial': 144},
      3: {'min': 24, 'max': 144, 'initial': 144},
      4: {'min': 32, 'max': 142, 'initial': 142},
      5: {'min': 65, 'max': 130, 'initial': 130},
      6: {'min': 50, 'max': 130, 'initial': 130},
      7: {'min': 52, 'max': 120, 'initial': 120},
      8: {'min': 40, 'max': 145, 'initial': 145},
      9: {'min': 50, 'max': 135, 'initial': 135},
      10: {'min': 70, 'max': 130, 'initial': 130},
      11: {'min': 24, 'max': 140, 'initial': 50},
      12: {'min': 56, 'max': 126, 'initial': 90},
      13: {'min': 64, 'max': 112, 'initial': 90},
      14: {'min': 70, 'max': 126, 'initial': 100},
      15: {'min': 90, 'max': 90, 'initial': 90},
    };
  }

  @override
  List<SignMovement> orderMovements(List<SignMovement> movements) {
    final orderedMovements = <SignMovement>[];
    orderedMovements
        .addAll(movements.where((m) => [4, 6, 3, 7, 2, 8].contains(m.servoId)));
    orderedMovements
        .addAll(movements.where((m) => [1, 10, 11].contains(m.servoId)));
    orderedMovements.addAll(movements.where((m) => [5, 9].contains(m.servoId)));
    orderedMovements
        .addAll(movements.where((m) => [12, 13, 14].contains(m.servoId)));
    return orderedMovements;
  }
}
