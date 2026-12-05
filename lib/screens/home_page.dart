import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/clothing.dart';
import '../services/cart_service.dart';
import '../theme/app_theme.dart';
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
  late final Stream<int> _cartCount = CartService().watchCartCount(
    widget.user.id,
  );

  void _openDetail(Clothing c) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(clothing: c, userId: widget.user.id),
      ),
    );
  }

  /// Icône du panier avec pastille du nombre d'articles.
  Widget _cartIcon(int count, {required bool active}) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      backgroundColor: AppColors.gold,
      textColor: Colors.white,
      child: Icon(active ? Icons.shopping_bag : Icons.shopping_bag_outlined),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(kAppName)),
      // IndexedStack garde l'état de chaque onglet (recherche, filtres...)
      body: IndexedStack(
        index: _index,
        children: [
          BuyPage(onSelect: _openDetail),
          CartPage(userId: widget.user.id),
          ProfilePage(userId: widget.user.id),
        ],
      ),
      bottomNavigationBar: StreamBuilder<int>(
        stream: _cartCount,
        builder: (context, snapshot) {
          final count = snapshot.data ?? 0;
          return DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: BottomNavigationBar(
              currentIndex: _index,
              onTap: (i) => setState(() => _index = i),
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.storefront_outlined),
                  activeIcon: Icon(Icons.storefront),
                  label: 'Acheter',
                ),
                BottomNavigationBarItem(
                  icon: _cartIcon(count, active: false),
                  activeIcon: _cartIcon(count, active: true),
                  label: 'Panier',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
