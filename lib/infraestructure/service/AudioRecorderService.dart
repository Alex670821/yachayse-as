import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';

class AudioRecorderService {
  final AudioRecorder _recorder = AudioRecorder();

  /// Solicita permisos necesarios y maneja casos especiales (denegado permanente)
  Future<bool> requestPermissions() async {
    var micStatus = await Permission.microphone.request();
    var storageStatus = await Permission.storage.request();

    if (micStatus.isGranted && storageStatus.isGranted) {
      return true;
    }

    // Si el usuario negó permanentemente, ayúdalo a ir a ajustes
    if (micStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied) {
      // Puedes mostrar un diálogo y luego:
      await openAppSettings();
    }

    return false;
  }

  Future<void> startRecording(String filePath) async {
    if (await requestPermissions()) {
      await _recorder.start(const RecordConfig(), path: filePath);
    } else {
      throw Exception(
          "Permiso denegado para acceder al micrófono o almacenamiento. Actívalo en Ajustes.");
    }
  }

  Future<void> stopRecording() async {
    await _recorder.stop();
  }
}
