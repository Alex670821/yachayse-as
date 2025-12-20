import 'dart:typed_data';
import 'package:usb_serial/usb_serial.dart';
import 'ConnectionService.dart';

class UsbConnectionService implements ConnectionService {
  UsbPort? _port;
  bool _isConnected = false;

  // Simulación de recepción de datos como Stream<String>
  final Stream<String>? _onDataReceived = null;

  @override
  bool get isConnected => _isConnected;

  Future<List<UsbDevice>> getAvailableUsbDevices() async {
    return await UsbSerial.listDevices();
  }

  Future<bool> connectToDevice(UsbDevice device) async {
    _port = await device.create();
    if (_port == null) return false;
    _isConnected = await _port!.open();
    return _isConnected;
  }

  @override
  Future<void> connect() async {
    // Implementación opcional
  }

  @override
  Future<void> disconnect() async {
    await _port?.close();
    _isConnected = false;
  }

  @override
  Future<void> sendData(dynamic data) async {
    if (!_isConnected || _port == null) throw Exception("No conectado");
    Uint8List bytes;
    if (data is String) {
      bytes = Uint8List.fromList(data.codeUnits);
    } else if (data is List<int>) {
      bytes = Uint8List.fromList(data);
    } else if (data is Uint8List) {
      bytes = data;
    } else {
      throw Exception("Formato de datos no soportado");
    }
    await _port!.write(bytes);
  }

  @override
  Future<String> getDeviceInfo() async {
    // Devuelve información básica del puerto/dispositivo, NO nullable
    return _port?.toString() ?? "No device connected";
  }

  @override
  Stream<String>? get onDataReceived => _onDataReceived;
}
