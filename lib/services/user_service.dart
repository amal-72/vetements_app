import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

class UserService {
  final _users = FirebaseFirestore.instance.collection('users');

  /// Lit les infos de l'utilisateur en base.
  Future<AppUser?> getUser(String userId) async {
    if (userId.isEmpty) return null;
    final doc = await _users.doc(userId).get();
    if (!doc.exists) return null;
    return AppUser.fromDoc(doc);
  }

  /// Sauvegarde les infos modifiables du profil (le login ne change pas).
  Future<void> updateProfile(
    String userId, {
    required String password,
    required String birthday,
    required String address,
    required String zipCode,
    required String city,
  }) {
    return _users.doc(userId).update({
      'password': password,
      'birthday': birthday,
      'address': address,
      'zipCode': zipCode,
      'city': city,
    });
  }
}
