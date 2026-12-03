import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/secrets.dart';
import 'category_detector.dart';

class GeminiCategoryDetector implements CategoryDetector {
  // Clé lue dans lib/config/secrets.dart (ou passée avec --dart-define).
  static const _apiKey = String.fromEnvironment(
    'GEMINI_KEY',
    defaultValue: Secrets.geminiKey,
  );
  static const _model = 'gemini-3.5-flash-lite';

  static const categories = [
    'Pantalon',
    'Short',
    'Haut',
    'Veste',
    'Robe',
    'Chaussures',
  ];

  @override
  Future<String?> detect(Uint8List imageBytes, String mimeType) async {
    if (_apiKey.isEmpty) {
      debugPrint(
        'Clé Gemini absente : renseigne-la dans lib/config/secrets.dart',
      );
      return null;
    }
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent',
    );
    final prompt =
        'Quelle est la catégorie du vêtement sur cette image ? '
        'Réponds par un seul mot, exactement parmi : ${categories.join(', ')}.';

    try {
      final res = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': _apiKey,
        },
        body: jsonEncode({
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': prompt},
                {
                  'inline_data': {
                    'mime_type': mimeType,
                    'data': base64Encode(imageBytes),
                  },
                },
              ],
            },
          ],
        }),
      );

      if (res.statusCode != 200) {
        debugPrint('Erreur Gemini ${res.statusCode} : ${res.body}');
        return null;
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final parts = data['candidates'][0]['content']['parts'] as List;
      final text = parts
          .map((p) => (p['text'] ?? '').toString())
          .join(' ')
          .toLowerCase();

      // On associe la réponse à l'une des 6 catégories connues.
      for (final c in categories) {
        if (text.contains(c.toLowerCase())) return c;
      }
      debugPrint('Réponse Gemini non reconnue : $text');
      return null;
    } catch (e) {
      debugPrint('Erreur détection catégorie : $e');
      return null;
    }
  }
}
