import 'package:usb_serial/usb_serial.dart';
import 'dart:typed_data';
import 'package:yachaysenas/infraestructure/service/sign_movement.dart';

class RobotController {
  UsbPort? _port;
  bool _isConnected = false;
  static const int _baudRate = 9600;

  final Map<int, Map<String, int>> _servoLimits = {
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
  };

  int _restrictAngle(int servoId, int angle) {
    if (!_servoLimits.containsKey(servoId)) return angle;
    final min = _servoLimits[servoId]!['min']!;
    final max = _servoLimits[servoId]!['max']!;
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

    Future<void> sendAllAnglesSimultaneous(List<SignMovement> movements) async {
      if (!_isConnected) throw Exception('No hay conexión USB');
      if (movements.length != 15) throw Exception('Se requieren 15 ángulos');
      // Prepara el paquete: [201, a1, a2, ..., a15]
      final packet = Uint8List(16);
      packet[0] = 201; // Código de inicio de trama
      for (int i = 0; i < 15; i++) {
        final safeAngle = _restrictAngle(i + 1, movements[i].angle);
        packet[i + 1] = safeAngle;
      }
      await _port!.write(packet);
      print('Paquete enviado para mover todos los servos simultáneamente');
    }

  Future<bool> connect(UsbDevice device) async {
    try {
      _port = await device.create();
      if (_port == null) return false;
      _isConnected = await _port!.open();
      if (!_isConnected) return false;
      await _port!.setPortParameters(_baudRate, UsbPort.DATABITS_8,
          UsbPort.STOPBITS_1, UsbPort.PARITY_NONE);
      await _port!.setDTR(true);
      await _port!.setRTS(true);
      print('Conexión USB establecida con éxito');
      return true;
    } catch (e) {
      print("Error de conexión: $e");
      _isConnected = false;
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      await _port?.close();
      _isConnected = false;
      print('Desconexión USB completada');
    } catch (e) {
      print('Error al desconectar: $e');
    }
  }

  // AJUSTE: Aumenta el delayMs a 150 (más lento y seguro)
  Future<void> sendCommand(int servoId, int angle, {int delayMs = 150}) async {
    if (!_isConnected || servoId < 1 || servoId > 15)
      throw Exception('Conexión o ID inválido');
    final safeAngle = _restrictAngle(servoId, angle);
    try {
      await _port!.write(Uint8List.fromList([200]));
      await Future.delayed(Duration(milliseconds: delayMs));
      await _port!.write(Uint8List.fromList([servoId, safeAngle]));
      print(
          "Comando enviado: Servo $servoId a $safeAngle° con retraso $delayMs ms");
    } catch (e) {
      print("Error enviando comando: $e");
      throw Exception("Error al enviar comando al servo $servoId");
    }
  }

  // AJUSTE: speedMs más lento por defecto (150ms)
  Future<void> executeSign(List<SignMovement> movements,
      {int speedMs = 150}) async {
    if (!_isConnected) throw Exception('No hay conexión USB');
    try {
      final orderedMovements = <SignMovement>[];
      orderedMovements.addAll(movements.where((m) =>
          [4, 6, 3, 7, 2, 8].contains(m.servoId))); // Índice, medio, anular
      orderedMovements.addAll(
          movements.where((m) => [1, 10, 11].contains(m.servoId))); // Pulgar
      orderedMovements.addAll(
          movements.where((m) => [5, 9].contains(m.servoId))); // Meñique
      orderedMovements.addAll(movements
          .where((m) => [12, 13, 14].contains(m.servoId))); // Articulaciones

      for (var movement in orderedMovements) {
        final safeAngle = _restrictAngle(movement.servoId, movement.angle);
        await _port!.write(Uint8List.fromList([200]));
        await Future.delayed(Duration(milliseconds: speedMs));
        await _port!.write(Uint8List.fromList([movement.servoId, safeAngle]));
        print(
            'Añadiendo al comando: Servo ${movement.servoId} (${movement.description}) a $safeAngle° con velocidad $speedMs ms');
      }
      await _port!.write(Uint8List.fromList([200]));
      await Future.delayed(Duration(milliseconds: speedMs));
      await _port!.write(Uint8List.fromList([15, 90]));
      print('Añadiendo al comando: Servo 15 a 90° con velocidad $speedMs ms');
      print('Comando completo enviado para todos los servos');
    } catch (e) {
      print('Error ejecutando seña: $e');
      throw Exception('Error al enviar comandos al brazo: $e');
    }
  }

  // AJUSTE: speedMs más lento por defecto (150ms)
  Future<void> resetToInitial({int speedMs = 150}) async {
    if (!_isConnected) throw Exception('No hay conexión USB');
    try {
      for (int i = 1; i <= 14; i++) {
        final initialAngle = _servoLimits[i]!['initial']!;
        await _port!.write(Uint8List.fromList([200]));
        await Future.delayed(Duration(milliseconds: speedMs));
        await _port!.write(Uint8List.fromList([i, initialAngle]));
        print(
            'Añadiendo al comando de reset: Servo $i a $initialAngle° con velocidad $speedMs ms');
      }
      await _port!.write(Uint8List.fromList([200]));
      await Future.delayed(Duration(milliseconds: speedMs));
      await _port!.write(Uint8List.fromList([15, 90]));
      print(
          'Añadiendo al comando de reset: Servo 15 a 90° con velocidad $speedMs ms');
      print('Comando de reset enviado para todos los servos');
    } catch (e) {
      print('Error reseteando posición: $e');
      throw Exception('Error al resetear posición: $e');
    }
  }
}
