import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/service/translation_service.dart';

class GoogleTranslationService implements TranslationService {
  final String apiKey;

  GoogleTranslationService(this.apiKey);

  @override
  Future<String> translateToQuechua(String text) async {
    if (text.trim().isEmpty) return '';
    final url = Uri.parse(
      'https://translation.googleapis.com/language/translate/v2?key=$apiKey',
    );
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'q': text, 'source': 'es', 'target': 'qu', 'format': 'text'}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data']['translations'][0]['translatedText'] ?? '';
    }
    return '';
  }

  @override
  Future<String> translateToSpanish(String text) async {
    if (text.trim().isEmpty) return '';
    final url = Uri.parse(
      'https://translation.googleapis.com/language/translate/v2?key=$apiKey',
    );
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'q': text, 'source': 'qu', 'target': 'es', 'format': 'text'}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['data']['translations'][0]['translatedText'] ?? '';
    }
    return '';
  }
}
