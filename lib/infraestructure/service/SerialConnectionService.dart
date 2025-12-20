import 'dart:async';
import 'dart:typed_data';
import 'package:usb_serial/usb_serial.dart';

class SerialConnectionService {
  // Variables de estado
  UsbPort? _port;
  bool _isConnected = false;
  StreamSubscription<Uint8List>? _dataSubscription;
  final List<StreamSubscription> _activeSubscriptions = [];

  // Controladores de flujo
  final StreamController<Uint8List> _incomingDataController =
      StreamController<Uint8List>.broadcast();
  final StreamController<bool> _connectionStateController =
      StreamController<bool>.broadcast();
  final StreamController<String> _statusMessageController =
      StreamController<String>.broadcast();
  final StreamController<UsbDevice> _deviceUpdateController =
      StreamController<UsbDevice>.broadcast();

  // Configuración constante
  static const Duration _connectionTimeout = Duration(seconds: 5);
  static const Duration _commandDelay = Duration(milliseconds: 10);
  static const int _defaultBaudRate = 9600;
  static const int _dataBits = 8;
  static const int _stopBits = UsbPort.STOPBITS_1;
  static const int _parity = UsbPort.PARITY_NONE;
  static const int _initializationCommand = 200;

  // Getters públicos
  bool get isConnected => _isConnected;
  Stream<bool> get connectionStream => _connectionStateController.stream;
  Stream<String> get statusStream => _statusMessageController.stream;
  Stream<Uint8List> get dataStream => _incomingDataController.stream;
  Stream<UsbDevice> get deviceStream => _deviceUpdateController.stream;

  // Conexión del dispositivo
  Future<void> connect(UsbDevice device) async {
    try {
      await _safeDisconnect();
      _logStatus("Conectando a ${device.deviceName}...");

      _port = await device.create().timeout(_connectionTimeout);
      _isConnected = await _port!.open().timeout(_connectionTimeout);

      if (!_isConnected) throw Exception("No se pudo abrir el puerto serial");

      await _configurePortSettings();
      _setupDataListeners();
      await _sendInitializationSequence();

      _connectionStateController.add(true);
      _logStatus("Conexión exitosa con ${device.deviceName}");
    } catch (e) {
      _logStatus("Error de conexión: ${_formatError(e)}");
      await _safeDisconnect();
      rethrow;
    }
  }

  Future<List<UsbDevice>> getAvailableDevices() async {
    List<UsbDevice> devices = await UsbSerial.listDevices();
    return devices;
  }

  // Desconectar
  Future<void> disconnect() async {
    try {
      await _safeDisconnect();
      _connectionStateController.add(false);
      _logStatus("Desconectado correctamente");
    } catch (e) {
      _logStatus("Error al desconectar: ${_formatError(e)}");
    }
  }

  // Enviar datos
  Future<void> sendData(Uint8List data, {bool isCritical = false}) async {
    if (!isConnected) {
      _logStatus("No hay conexión activa");
      throw Exception("Dispositivo no conectado");
    }

    try {
      await _port!.write(data).timeout(
        _connectionTimeout,
        onTimeout: () {
          if (isCritical) _safeDisconnect();
          throw TimeoutException("Tiempo de espera agotado al enviar datos");
        },
      );

      _logStatus("Datos enviados (${data.length} bytes)");
    } catch (e) {
      _logStatus("Error al enviar datos: ${_formatError(e)}");
      if (isCritical) await _safeDisconnect();
      rethrow;
    }
  }

  // Enviar comandos de servo
  Future<void> sendServoCommand(int servoId, int position,
      {bool isCritical = true}) async {
    _validateServoParameters(servoId, position);

    try {
      await sendData(Uint8List.fromList([_initializationCommand]),
          isCritical: isCritical);
      await Future.delayed(_commandDelay);
      await sendData(Uint8List.fromList([servoId, position]),
          isCritical: isCritical);
      _logStatus("Servo $servoId movido a $position°");
    } catch (e) {
      _logStatus("Error moviendo servo: ${_formatError(e)}");
      rethrow;
    }
  }

  // Enviar múltiples comandos
  Future<void> sendMultipleCommands(Map<int, int> commands) async {
    for (final entry in commands.entries) {
      await sendServoCommand(entry.key, entry.value, isCritical: false);
      await Future.delayed(_commandDelay);
    }
  }

  // Liberar recursos
  void dispose() {
    _safeDisconnect();
    _incomingDataController.close();
    _connectionStateController.close();
    _statusMessageController.close();
    _deviceUpdateController.close();
  }

  // Métodos privados
  Future<void> _safeDisconnect() async {
    await _cancelAllSubscriptions();
    await _port?.close().timeout(_connectionTimeout);
    _port = null;
    _isConnected = false;
  }

  Future<void> _cancelAllSubscriptions() async {
    for (final sub in _activeSubscriptions) {
      await sub.cancel();
    }
    _activeSubscriptions.clear();
    await _dataSubscription?.cancel();
    _dataSubscription = null;
  }

  Future<void> _configurePortSettings() async {
    await _port!.setDTR(true);
    await _port!.setRTS(true);
    await _port!.setPortParameters(
      _defaultBaudRate,
      _dataBits,
      _stopBits,
      _parity,
    );
  }

  // Configurar escuchas de datos
  void _setupDataListeners() {
    _dataSubscription = _port?.inputStream?.listen(
      (data) {
        _incomingDataController.add(data);
        _logStatus("Datos recibidos: ${_formatIncomingData(data)}");
      },
      onError: (error) {
        _logStatus("Error en flujo de datos: ${_formatError(error)}");
        _safeDisconnect();
      },
      onDone: () {
        _logStatus("Conexión cerrada por el dispositivo");
        _safeDisconnect();
      },
    );

    if (_dataSubscription != null) {
      _activeSubscriptions.add(_dataSubscription!);
    }
  }

  // Enviar secuencia de inicialización
  Future<void> _sendInitializationSequence() async {
    try {
      await sendData(Uint8List.fromList([_initializationCommand]));
      await Future.delayed(_commandDelay);
      await sendData(Uint8List.fromList([1, 90])); // Posición inicial
      _logStatus("Comandos de inicialización enviados");
    } catch (e) {
      _logStatus("Error en inicialización: ${_formatError(e)}");
    }
  }

  // Validar parámetros del servo
  void _validateServoParameters(int servoId, int position) {
    if (servoId < 1 || servoId > 15) {
      _logStatus("ID de servo inválido (1-15)");
      throw ArgumentError("ID de servo fuera de rango");
    }
    if (position < 0 || position > 180) {
      _logStatus("Ángulo inválido (0-180)");
      throw ArgumentError("Ángulo fuera de rango");
    }
  }

  // Formatear datos entrantes
  String _formatIncomingData(Uint8List data) {
    if (data.isEmpty) return "0 bytes";
    if (data.length <= 4) return data.toString();
    return "${data.sublist(0, 4)}... (${data.length} bytes)";
  }

  // Formatear errores
  String _formatError(dynamic error) {
    return error.toString().replaceAll(RegExp(r'  +'), ' ').trim();
  }

  // Log de estado
  void _logStatus(String message) {
    _statusMessageController
        .add("${DateTime.now().toIso8601String()}: $message");
  }
}
