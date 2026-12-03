import 'package:cloud_firestore/cloud_firestore.dart';

class Clothing {
  final String id;
  final String title;
  final String imageUrl;
  final String category;
  final String size;
  final String brand;
  final double price;

  Clothing({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
  });

  factory Clothing.fromDoc(DocumentSnapshot doc) {
    final m = doc.data() as Map<String, dynamic>;
    return Clothing(
      id: doc.id,
      title: m['title'] ?? '',
      imageUrl: m['imageUrl'] ?? '',
      category: m['category'] ?? '',
      size: m['size'] ?? '',
      brand: m['brand'] ?? '',
      price: (m['price'] as num? ?? 0).toDouble(),
    );
  }
}
