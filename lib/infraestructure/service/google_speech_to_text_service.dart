import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart'; // Para rootBundle
import 'package:googleapis_auth/auth_io.dart';
import 'package:googleapis/speech/v1.dart';
import '../../domain/service/speech_to_text_service.dart';

class GoogleSpeechToTextService implements SpeechToTextService {
  static const _credentialsPath =
      'assets/credentials/quechuatranscriber-6b77b589e777.json';
  final _scopes = [SpeechApi.cloudPlatformScope];

  Future<SpeechApi> _getSpeechApi() async {
    final jsonString = await rootBundle.loadString(_credentialsPath);
    final jsonCredentials = jsonDecode(jsonString);
    final authClient = await clientViaServiceAccount(
      ServiceAccountCredentials.fromJson(jsonCredentials),
      _scopes,
    );
    return SpeechApi(authClient);
  }

  @override
  Future<String> transcribe(File audioFile,
      {String languageCode = 'es-EC'}) async {
    final speechApi = await _getSpeechApi();
    final audioBytes = await audioFile.readAsBytes();
    final audioContent = base64Encode(audioBytes);

    final config = RecognitionConfig()
      ..encoding = 'LINEAR16'
      ..sampleRateHertz = 44100 // <-- CORREGIDO
      ..languageCode = languageCode
      ..enableAutomaticPunctuation = true;

    final audio = RecognitionAudio()..content = audioContent;

    final response = await speechApi.speech.recognize(
      RecognizeRequest()
        ..config = config
        ..audio = audio,
    );

    return response.results?.isNotEmpty == true
        ? response.results!.first.alternatives!.first.transcript ?? ''
        : '';
  }
}
