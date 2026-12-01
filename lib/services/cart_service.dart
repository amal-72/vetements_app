import 'package:cloud_firestore/cloud_firestore.dart';

class CartService {
  final _users = FirebaseFirestore.instance.collection('users');

  /// Ajoute l'id du vêtement dans le champ "cart" de l'utilisateur.
  Future<void> addToCart(String userId, String clothingId) {
    return _users.doc(userId).update({
      'cart': FieldValue.arrayUnion([clothingId]),
    });
  }
}