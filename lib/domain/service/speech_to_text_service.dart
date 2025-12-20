import 'dart:io';

abstract class SpeechToTextService {
  Future<String> transcribe(File audioFile, {String languageCode});
}
