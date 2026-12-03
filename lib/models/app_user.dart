import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String id;
  final String login;
  final String password;
  final String birthday;
  final String address;
  final String zipCode;
  final String city;
  final List<String> cart;

  AppUser({
    required this.id,
    required this.login,
    required this.password,
    this.birthday = '',
    this.address = '',
    this.zipCode = '',
    this.city = '',
    this.cart = const [],
  });

  factory AppUser.fromDoc(DocumentSnapshot doc) {
    final m = doc.data() as Map<String, dynamic>;
    return AppUser(
      id: doc.id,
      login: m['login'] ?? '',
      password: m['password'] ?? '',
      birthday: m['birthday'] ?? '',
      address: m['address'] ?? '',
      zipCode: m['zipCode'] ?? '',
      city: m['city'] ?? '',
      cart: List<String>.from(m['cart'] ?? []),
    );
  }
}
