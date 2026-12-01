import 'package:flutter/material.dart';
import '../models/app_user.dart';

class HomePage extends StatelessWidget {
  final AppUser user;
  const HomePage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accueil')),
      body: Center(child: Text('Bienvenue ${user.login}')),
    );
  }
}