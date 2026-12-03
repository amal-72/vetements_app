import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/clothing.dart';

class ClothingService {
  // Référence à la collection Firestore
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('clothes');

  // Récupérer tous les vêtements en temps réel
  Stream<List<Clothing>> watchAll() {
    return _col.snapshots().map(
      (snap) => snap.docs.map((d) => Clothing.fromDoc(d)).toList(),
    );
  }

  // Ajouter un nouveau vêtement dans Firestore
  Future<void> add({
    required String title,
    required String imageUrl,
    required String category,
    required String size,
    required String brand,
    required double price,
  }) async {
    await _col.add({
      'title': title,
      'imageUrl': imageUrl,
      'category': category,
      'size': size,
      'brand': brand,
      'price': price,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
