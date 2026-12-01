import 'package:flutter/material.dart';
import '../models/clothing.dart';
import '../services/clothing_service.dart';

class BuyPage extends StatelessWidget {
  final void Function(Clothing) onSelect;
  BuyPage({super.key, required this.onSelect});

  final _service = ClothingService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Clothing>>(
      stream: _service.watchAll(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const Center(child: Text('Aucun vêtement'));
        }
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, i) {
            final c = items[i];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                subtitle: Text('Taille : ${c.size}'),
                trailing: Text('${c.price.toStringAsFixed(2)} €'),
                onTap: () => onSelect(c),
              ),
            );
          },
        );
      },
    );
  }
}