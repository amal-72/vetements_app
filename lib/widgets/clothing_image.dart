import 'dart:convert';
import 'package:flutter/material.dart';

/// Affiche une image depuis une URL ou depuis du base64 ("data:image/...").
class ClothingImage extends StatelessWidget {
  final String source;
  final BoxFit fit;
  const ClothingImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    const fallback = Center(child: Icon(Icons.image_not_supported));

    if (source.startsWith('data:')) {
      try {
        final bytes = base64Decode(source.substring(source.indexOf(',') + 1));
        return Image.memory(
          bytes,
          fit: fit,
          errorBuilder: (_, __, ___) => fallback,
        );
      } catch (_) {
        return fallback;
      }
    }
    return Image.network(
      source,
      fit: fit,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}