class SignMovement {
  final int servoId;
  final int angle;
  final String description;
  final int delay;

  SignMovement({
    required this.servoId,
    required this.angle,
    required this.description,
    this.delay = 10,
  });
}
