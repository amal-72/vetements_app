import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/clothing.dart';

class ClothingService {
  final _col = FirebaseFirestore.instance.collection('clothes');

  /// Suit la liste des vêtements en temps réel.
  Stream<List<Clothing>> watchAll() {
    return _col.snapshots().map(
          (snap) => snap.docs.map((d) => Clothing.fromDoc(d)).toList(),
        );
  }

  /// Ajoute un nouveau vêtement en base.
  Future<void> add({
    required String title,
    required String imageUrl,
    required String category,
    required String size,
    required String brand,
    required double price,
  }) {
    return _col.add({
      'title': title,
      'imageUrl': imageUrl,
      'category': category,
      'size': size,
      'brand': brand,
      'price': price,
    });
  }
}