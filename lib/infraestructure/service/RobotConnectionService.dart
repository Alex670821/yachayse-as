import 'package:yachaysenas/infraestructure/service/sign_movement.dart';

abstract class RobotConnectionService {
  bool get isConnected;
  Future<bool> connect();
  Future<void> disconnect();
  Future<void> executeSign(List<SignMovement> movements, {int speedMs = 10});
  Future<void> resetToInitial({int speedMs = 10});
  Future<void> sendCommand(int servoId, int angle, {int delayMs = 10});
  String get connectionName;

  /// Nuevo método para probar servos individualmente desde el panel de sliders.
  Future<void> testServo(int servoId, double angle);

  /// Nuevo método para enviar todos los ángulos en simultáneo
  Future<void> sendAllAnglesSimultaneous(List<SignMovement> movements);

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

  List<SignMovement> orderMovements(List<SignMovement> movements) {
    final orderedMovements = <SignMovement>[];
    orderedMovements.addAll(movements.where((m) =>
        [4, 6, 3, 7, 2, 8].contains(m.servoId))); // Índice, medio, anular
    orderedMovements.addAll(
        movements.where((m) => [1, 10, 11].contains(m.servoId))); // Pulgar
    orderedMovements
        .addAll(movements.where((m) => [5, 9].contains(m.servoId))); // Meñique
    orderedMovements.addAll(movements
        .where((m) => [12, 13, 14].contains(m.servoId))); // Articulaciones
    return orderedMovements;
  }
}
