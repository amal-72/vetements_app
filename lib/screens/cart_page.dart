import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/cart_service.dart';
import '../theme/app_theme.dart';
import '../widgets/clothing_image.dart';

/// Seuil d'affichage de la livraison offerte (décoratif).
const _freeShipping = 100.0;

class CartPage extends StatefulWidget {
  final String userId;
  const CartPage({super.key, required this.userId});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _cart = CartService();
  late final Stream<List<Clothing>> _stream = _cart.watchCart(widget.userId);

  /// Retire un vêtement du panier (le total se met à jour via le stream).
  Future<void> _remove(Clothing c) async {
    try {
      await _cart.removeFromCart(widget.userId, c.id);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Article retiré')));
      }
    } catch (e) {
      debugPrint('Erreur suppression panier : $e');
    }
  }

  Widget _header(int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count ARTICLE${count > 1 ? 'S' : ''}',
            style: AppTheme.caps(color: AppColors.gold),
          ),
          const SizedBox(height: 8),
          Text('Mon panier', style: AppTheme.serif(34)),
        ],
      ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: AppColors.sand,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 40,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 20),
            Text('Votre panier est vide', style: AppTheme.serif(24)),
            const SizedBox(height: 8),
            const Text(
              "Parcourez l'onglet Acheter pour découvrir la collection.",
              style: TextStyle(color: AppColors.muted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Barre de progression vers la livraison offerte.
  Widget _shipping(double total) {
    final remaining = total >= _freeShipping ? 0.0 : _freeShipping - total;
    final progress = (total / _freeShipping).clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.local_shipping_outlined,
              size: 18,
              color: AppColors.gold,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                remaining == 0
                    ? 'Livraison offerte'
                    : 'Plus que ${remaining.toStringAsFixed(2)} € '
                          'pour la livraison offerte',
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          minHeight: 4,
          color: AppColors.gold,
          backgroundColor: AppColors.sand,
        ),
      ],
    );
  }

  /// Liste des vêtements, avec la croix de suppression à droite.
  Widget _list(List<Clothing> items) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: items.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) return _header(items.length);
            final c = items[i - 1];
            return _CartRow(clothing: c, onRemove: () => _remove(c));
          },
        ),
      ),
    );
  }

  /// Carte récapitulative (grand écran).
  Widget _summaryCard(List<Clothing> items, double total) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('RÉCAPITULATIF', style: AppTheme.caps(color: AppColors.gold)),
          const SizedBox(height: 18),
          for (final c in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      c.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${c.price.toStringAsFixed(2)} €',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          const Divider(),
          const SizedBox(height: 16),
          _shipping(total),
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'TOTAL',
                style: AppTheme.caps(size: 12, color: AppColors.ink),
              ),
              Text(
                '${total.toStringAsFixed(2)} €',
                style: AppTheme.serif(28, weight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Barre de total fixée en bas (mobile).
  Widget _totalBar(double total) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _shipping(total),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TOTAL',
                style: AppTheme.caps(size: 12, color: AppColors.ink),
              ),
              Text(
                '${total.toStringAsFixed(2)} €',
                style: AppTheme.serif(26, weight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Clothing>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) return _empty();

        final total = items.fold<double>(0, (sum, c) => sum + c.price);

        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 900) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _list(items)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 20, 24, 20),
                    child: SizedBox(
                      width: 340,
                      child: _summaryCard(items, total),
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: [
                Expanded(child: _list(items)),
                _totalBar(total),
              ],
            );
          },
        );
      },
    );
  }
}

/// Ligne du panier : image, infos, croix de suppression à droite.
class _CartRow extends StatelessWidget {
  final Clothing clothing;
  final VoidCallback onRemove;
  const _CartRow({required this.clothing, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final c = clothing;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
      ),
      child: SizedBox(
        height: 110,
        child: Row(
          children: [
            SizedBox(
              width: 90,
              height: 110,
              child: ColoredBox(
                color: AppColors.sand,
                child: ClothingImage(source: c.imageUrl),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.category.toUpperCase(),
                      style: AppTheme.caps(size: 10, color: AppColors.gold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      c.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.serif(17, height: 1.2),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Taille ${c.size}  •  ${c.price.toStringAsFixed(2)} €',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'Retirer du panier',
              icon: const Icon(Icons.close),
              onPressed: onRemove,
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
