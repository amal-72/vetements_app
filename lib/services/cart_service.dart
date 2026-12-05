import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/clothing.dart';

class CartService {
  final _users = FirebaseFirestore.instance.collection('users');
  final _clothes = FirebaseFirestore.instance.collection('clothes');

  /// Ajoute l'id du vêtement dans le champ "cart" de l'utilisateur.
  Future<void> addToCart(String userId, String clothingId) async {
    if (userId.isEmpty || clothingId.isEmpty) {
      debugPrint(
        'addToCart : id vide (userId="$userId", clothingId="$clothingId")',
      );
      return;
    }
    await _users.doc(userId).update({
      'cart': FieldValue.arrayUnion([clothingId]),
    });
  }

  /// Retire l'id du vêtement du panier.
  Future<void> removeFromCart(String userId, String clothingId) async {
    if (userId.isEmpty || clothingId.isEmpty) {
      debugPrint(
        'removeFromCart : id vide (userId="$userId", clothingId="$clothingId")',
      );
      return;
    }
    await _users.doc(userId).update({
      'cart': FieldValue.arrayRemove([clothingId]),
    });
  }

  /// Nombre d'articles dans le panier, en temps réel (pastille de la barre).
  Stream<int> watchCartCount(String userId) {
    if (userId.isEmpty) return Stream.value(0);
    return _users.doc(userId).snapshots().map((doc) {
      final ids = List<String>.from(doc.data()?['cart'] ?? []);
      return ids.where((id) => id.trim().isNotEmpty).length;
    });
  }

  /// Suit le panier en temps réel et renvoie les vêtements correspondants.
  Stream<List<Clothing>> watchCart(String userId) {
    if (userId.isEmpty) {
      debugPrint('watchCart : userId vide');
      return Stream.value([]);
    }
    return _users.doc(userId).snapshots().asyncMap((userDoc) async {
      final data = userDoc.data();
      final ids = List<String>.from(data?['cart'] ?? []);
      final items = <Clothing>[];
      for (final id in ids) {
        if (id.trim().isEmpty) continue; // ignore les valeurs vides
        final doc = await _clothes.doc(id).get();
        if (doc.exists) {
          items.add(Clothing.fromDoc(doc));
        }
      }
      return items;
    });
  }
}
