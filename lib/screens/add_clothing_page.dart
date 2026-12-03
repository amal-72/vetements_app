
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../services/category_detector.dart';
import '../services/clothing_service.dart';
import '../services/gemini_category_detector.dart';

class AddClothingPage extends StatefulWidget {
  const AddClothingPage({super.key});

  @override
  State<AddClothingPage> createState() => _AddClothingPageState();
}

class _AddClothingPageState extends State<AddClothingPage> {
  final CategoryDetector _detector = GeminiCategoryDetector();
  final _service = ClothingService();
  final _picker = ImagePicker();

  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _sizeCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();

  Uint8List? _imageBytes;
  String _mime = 'image/jpeg';
  bool _detecting = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [
      _titleCtrl,
      _categoryCtrl,
      _sizeCtrl,
      _brandCtrl,
      _priceCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  /// Choisit l'image puis demande la catégorie à l'IA.
  Future<void> _pickImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      imageQuality: 70,
    );

    if (file == null) return;

    final bytes = await file.readAsBytes();

    setState(() {
      _imageBytes = bytes;
      _mime = file.mimeType ?? 'image/jpeg';
      _categoryCtrl.text = '';
      _detecting = true;
    });

    final category = await _detector.detect(bytes, _mime);

    if (!mounted) return;

    setState(() {
      _categoryCtrl.text = category ?? '';
      _detecting = false;
    });

    if (category == null) {
      _msg('Catégorie non détectée, essaie une autre image');
    }
  }

  Future<void> _save() async {
    if (_imageBytes == null ||
        _titleCtrl.text.trim().isEmpty ||
        _categoryCtrl.text.isEmpty ||
        _sizeCtrl.text.trim().isEmpty ||
        _brandCtrl.text.trim().isEmpty ||
        _priceCtrl.text.isEmpty) {
      _msg('Remplis tous les champs et choisis une image');
      return;
    }

    final imageData =
        'data:$_mime;base64,${base64Encode(_imageBytes!)}';

    if (imageData.length > 900000) {
      _msg('Image trop lourde, choisis-en une plus petite');
      return;
    }

    setState(() => _saving = true);

    try {
      await _service.add(
        title: _titleCtrl.text.trim(),
        imageUrl: imageData,
        category: _categoryCtrl.text,
        size: _sizeCtrl.text.trim(),
        brand: _brandCtrl.text.trim(),
        price: double.parse(_priceCtrl.text),
      );

      if (!mounted) return;

      _msg('Vêtement ajouté');
      Navigator.pop(context);
    } catch (e) {
      print('Erreur ajout vêtement : $e');

      if (mounted) {
        setState(() => _saving = false);
        _msg("Erreur lors de l'enregistrement");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau vêtement')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_imageBytes != null)
                SizedBox(
                  height: 220,
                  child: Image.memory(
                    _imageBytes!,
                    fit: BoxFit.contain,
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _detecting ? null : _pickImage,
                icon: const Icon(Icons.photo),
                label: Text(
                  _imageBytes == null
                      ? 'Choisir une image'
                      : "Changer l'image",
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Titre',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _categoryCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Catégorie (détectée automatiquement)',
                  border: const OutlineInputBorder(),
                  suffixIcon: _detecting
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _sizeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Taille',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _brandCtrl,
                decoration: const InputDecoration(
                  labelText: 'Marque',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _priceCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: 'Prix (€)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: (_saving || _detecting) ? null : _save,
                child: const Text('Valider'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
