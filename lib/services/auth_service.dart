import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/app_user.dart';

class AuthService {
  final _users = FirebaseFirestore.instance.collection('users');

  /// Retourne l'utilisateur si login/password sont corrects, sinon null.
  Future<AppUser?> signIn(String login, String password) async {
    if (login.trim().isEmpty || password.isEmpty) {
      debugPrint('Login ou mot de passe vide');
      return null;
    }
    try {
      final result = await _users
          .where('login', isEqualTo: login.trim())
          .where('password', isEqualTo: password)
          .limit(1)
          .get();

      if (result.docs.isEmpty) {
        debugPrint('Utilisateur introuvable');
        return null;
      }
      return AppUser.fromDoc(result.docs.first);
    } catch (e) {
      debugPrint('Erreur de connexion : $e');
      return null;
    }
  }
}
