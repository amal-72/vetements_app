import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/cart_service.dart';
import '../theme/app_theme.dart';
import '../widgets/clothing_image.dart';

class DetailPage extends StatelessWidget {
  final Clothing clothing;
  final String userId;
  DetailPage({super.key, required this.clothing, required this.userId});

  final _cart = CartService();

  Future<void> _addToCart(BuildContext context) async {
    try {
      await _cart.addToCart(userId, clothing.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Ajouté au panier')));
      }
    } catch (e) {
      debugPrint('Erreur ajout panier : $e');
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Erreur lors de l'ajout")));
      }
    }
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Text(label.toUpperCase(), style: AppTheme.caps()),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _image() {
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: ColoredBox(
        color: AppColors.sand,
        child: ClothingImage(source: clothing.imageUrl),
      ),
    );
  }

  Widget _details(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          clothing.category.toUpperCase(),
          style: AppTheme.caps(color: AppColors.gold),
        ),
        const SizedBox(height: 10),
        Text(clothing.title, style: AppTheme.serif(32, height: 1.2)),
        const SizedBox(height: 12),
        Text(
          '${clothing.price.toStringAsFixed(2)} €',
          style: AppTheme.serif(26, weight: FontWeight.w600),
        ),
        const SizedBox(height: 24),
        const Divider(),
        _row('Catégorie', clothing.category),
        const Divider(),
        _row('Taille', clothing.size),
        const Divider(),
        _row('Marque', clothing.brand),
        const Divider(),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => _addToCart(context),
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Ajouter au panier'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(kAppName)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 800;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _image()),
                          const SizedBox(width: 48),
                          Expanded(child: _details(context)),
                        ],
                      )
                    : Column(
                        children: [
                          _image(),
                          const SizedBox(height: 24),
                          _details(context),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
