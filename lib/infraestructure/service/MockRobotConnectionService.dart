import 'RobotConnectionService.dart';
import 'sign_movement.dart';

class MockRobotConnectionService implements RobotConnectionService {
  @override
  bool get isConnected => false;

  @override
  Future<bool> connect() async => true;

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> executeSign(List<SignMovement> movements,
      {int speedMs = 10}) async {}

  @override
  Future<void> resetToInitial({int speedMs = 10}) async {}

  @override
  Future<void> sendCommand(int servoId, int angle, {int delayMs = 10}) async {}

  @override
  List<SignMovement> orderMovements(List<SignMovement> movements) {
    return movements;
  }

  @override
  int restrictAngle(int servoId, int angle) {
    return angle;
  }

  @override
  String get connectionName => "Sin conexión";

  @override
  Future<void> testServo(int servoId, double angle) async {
    // No hace nada en modo mock, pero cumple con la interfaz.
  }

  @override
  Future<void> sendAllAnglesSimultaneous(List<SignMovement> movements) async {
    // No hace nada en el mock, solo cumple la interfaz.
  }
}