import 'dart:typed_data';

/// Contrat de détection : on pourra remplacer Gemini par un autre
/// modèle (ex : TensorFlow.js) sans toucher au formulaire.
abstract class CategoryDetector {
  Future<String?> detect(Uint8List imageBytes, String mimeType);
}
