import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:yachaysenas/infraestructure/service/ConnectionService.dart';

class BluetoothConnectionService implements ConnectionService {
  BluetoothDevice? _device;
  BluetoothConnection? _connection;
  bool _isConnected = false;
  final StreamController<String> _dataController =
      StreamController<String>.broadcast();
  StreamSubscription<Uint8List>? _subscription;
  final String targetAddress = "98:D3:51:FE:99:A6"; // Dirección de BRAZO-CATO

  @override
  bool get isConnected => _isConnected;

  @override
  Stream<String>? get onDataReceived => _dataController.stream;

  @override
  Future<void> connect() async {
    try {
      // Buscar dispositivos emparejados
      print("Buscando dispositivos emparejados...");
      List<BluetoothDevice> devices =
          await FlutterBluetoothSerial.instance.getBondedDevices();
      print(
          "Dispositivos emparejados: ${devices.map((d) => '${d.address} (${d.name})').toList()}");

      if (devices.isEmpty) {
        throw Exception(
            "No se encontraron dispositivos emparejados. Por favor, empareja el dispositivo manualmente en los ajustes de Bluetooth.");
      }

      _device = devices.firstWhere(
        (d) => d.address == targetAddress,
        orElse: () => throw Exception(
            "Dispositivo BRAZO-CATO no encontrado o no emparejado. Por favor, empareja el dispositivo manualmente."),
      );

      print("Dispositivo encontrado: ${_device!.name} (${_device!.address})");

      // Conectar al dispositivo
      print("Intentando conectar a ${_device!.address}...");
      _connection = await BluetoothConnection.toAddress(_device!.address);
      print("Conexión establecida con éxito!");

      _isConnected = true;

      // Escuchar datos entrantes y manejar onDone
      _subscription = _connection!.input!.listen(
        (Uint8List data) {
          String receivedData = String.fromCharCodes(data);
          _dataController.add(receivedData);
          print("Datos recibidos: $receivedData");
        },
        onError: (error) {
          _isConnected = false;
          _dataController.addError(error);
          print("Error al recibir datos: $error");
        },
        onDone: () {
          _isConnected = false;
          print("Conexión cerrada por el dispositivo remoto");
          _subscription?.cancel();
        },
      );
    } catch (e) {
      _isConnected = false;
      print("Error durante la conexión: $e");
      throw Exception("Error al conectar vía Bluetooth: $e");
    }
  }

  @override
  Future<void> disconnect() async {
    try {
      print("Desconectando...");
      await _subscription?.cancel();
      await _connection?.close();
      _isConnected = false;
      print("Desconexión exitosa");
    } catch (e) {
      print("Error al desconectar: $e");
      throw Exception("Error al desconectar Bluetooth: $e");
    }
  }

  @override
  Future<void> sendData(String data) async {
    if (!_isConnected || _connection == null) {
      print("No hay conexión activa para enviar datos");
      throw Exception("No hay conexión Bluetooth activa");
    }
    try {
      print("Enviando datos: $data");
      _connection!.output.add(Uint8List.fromList(data.codeUnits));
      await _connection!.output.allSent;
      print("Datos enviados con éxito: $data");
    } catch (e) {
      print("Error al enviar datos: $e");
      throw Exception("Error al enviar datos vía Bluetooth: $e");
    }
  }

  @override
  Future<String> getDeviceInfo() async {
    return _device?.name ?? "BRAZO-CATO";
  }

  void dispose() {
    print("Cerrando BluetoothConnectionService...");
    _subscription?.cancel();
    _dataController.close();
    disconnect();
  }
}
