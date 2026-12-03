import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../models/clothing.dart';
import 'buy_page.dart';
import 'cart_page.dart';
import 'detail_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  final AppUser user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  void _openDetail(Clothing c) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(clothing: c, userId: widget.user.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      BuyPage(onSelect: _openDetail),
      CartPage(userId: widget.user.id),
      ProfilePage(userId: widget.user.id),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Vêtements App')),
      body: pages[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Acheter',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Panier',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}