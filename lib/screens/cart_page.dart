import 'package:flutter/material.dart';
import '../models/clothing.dart';
import '../services/cart_service.dart';

class CartPage extends StatelessWidget {
  final String userId;
  CartPage({super.key, required this.userId});

  final _cart = CartService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Clothing>>(
      stream: _cart.watchCart(userId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const Center(child: Text('Votre panier est vide'));
        }
        final total = items.fold<double>(0, (sum, c) => sum + c.price);

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final c = items[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: SizedBox(
                        width: 56,
                        height: 56,
                        child: Image.network(
                          c.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        ),
                      ),
                      title: Text(c.title),
                      subtitle: Text(
                          'Taille : ${c.size} • ${c.price.toStringAsFixed(2)} €'),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () async {
                          try {
                            await _cart.removeFromCart(userId, c.id);
                          } catch (e) {
                            print('Erreur suppression panier : $e');
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Text(
                'Total : ${total.toStringAsFixed(2)} €',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.right,
              ),
            ),
          ],
        );
      },
    );
  }
}