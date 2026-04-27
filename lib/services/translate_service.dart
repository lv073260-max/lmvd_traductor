import 'dart:convert';
import 'package:http/http.dart' as http;

class TranslateService {
  static Future<String> translate(String text, String from, String to) async {
    final encoded = Uri.encodeComponent(text);
    final url = Uri.parse(
      'https://api.mymemory.translated.net/get?q=$encoded&langpair=$from|$to',
    );
    try {
      final res = await http.get(url).timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['responseData']['translatedText'] ?? text;
      }
      return 'Error: ${res.statusCode}';
    } catch (e) {
      return 'Sin conexión a internet';
    }
  }
}
