import 'dart:async';

abstract class ConnectionService {
  bool get isConnected;
  Stream<String>? get onDataReceived;
  Future<void> connect();
  Future<void> disconnect();
  Future<void> sendData(String data);
  Future<String> getDeviceInfo();
}
