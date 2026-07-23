import 'dart:convert';
import 'package:http/http.dart' as http;

class LlmClient {
  // Read the API key from flutter run --dart-define=GEMINI_API_KEY=your_key
  static const String _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const String _defaultModel = 'gemini-2.5-flash-lite'; // Fast, cheap, primary model
  static const String _fallbackModel = 'gemini-2.5-pro'; // Fallback for complex logic

  /// Calls the Gemini API with the given prompt and system instructions.
  static Future<String> generateContent({
    required String prompt,
    String? systemInstruction,
    bool useFallback = false,
    bool expectJson = false,
  }) async {
    if (_apiKey.isEmpty) {
      throw Exception('GEMINI_API_KEY is not set. Use --dart-define=GEMINI_API_KEY=...');
    }

    final model = useFallback ? _fallbackModel : _defaultModel;
    final url = Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$_apiKey');

    final Map<String, dynamic> body = {
      "contents": [
        {
          "role": "user",
          "parts": [
            {"text": prompt}
          ]
        }
      ],
      "generationConfig": {
        "temperature": 0.1, // Keep it deterministic
        if (expectJson) "responseMimeType": "application/json",
      }
    };

    if (systemInstruction != null) {
      body["systemInstruction"] = {
        "parts": [
          {"text": systemInstruction}
        ]
      };
    }

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      String text = jsonResponse['candidates'][0]['content']['parts'][0]['text'];
      
      if (expectJson) {
        text = text.replaceAll('```json', '').replaceAll('```', '').trim();
      }
      
      return text;
    } else {
      throw Exception('Failed to generate content: ${response.statusCode} - ${response.body}');
    }
  }
}
