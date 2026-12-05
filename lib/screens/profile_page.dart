import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/user_service.dart';
import '../theme/app_theme.dart';
import 'add_clothing_page.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  final String userId;
  const ProfilePage({super.key, required this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _service = UserService();
  final _loginCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _birthdayCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _zipCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [
      _loginCtrl,
      _passwordCtrl,
      _birthdayCtrl,
      _addressCtrl,
      _zipCtrl,
      _cityCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Charge les infos de l'utilisateur depuis Firestore.
  Future<void> _load() async {
    try {
      final user = await _service.getUser(widget.userId);
      if (user != null) {
        _loginCtrl.text = user.login;
        _passwordCtrl.text = user.password;
        _birthdayCtrl.text = user.birthday;
        _addressCtrl.text = user.address;
        _zipCtrl.text = user.zipCode;
        _cityCtrl.text = user.city;
      }
    } catch (e) {
      debugPrint('Erreur chargement profil : $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  /// Ouvre le calendrier et écrit la date au format AAAA-MM-JJ.
  Future<void> _pickBirthday() async {
    final initial = DateTime.tryParse(_birthdayCtrl.text) ?? DateTime(2000);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      _birthdayCtrl.text = '${picked.year}-$m-$d';
    }
  }

  /// Sauvegarde le profil en base.
  Future<void> _save() async {
    if (_passwordCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le mot de passe ne peut pas être vide')),
      );
      return;
    }
    try {
      await _service.updateProfile(
        widget.userId,
        password: _passwordCtrl.text,
        birthday: _birthdayCtrl.text,
        address: _addressCtrl.text.trim(),
        zipCode: _zipCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Profil enregistré')));
      }
    } catch (e) {
      debugPrint('Erreur sauvegarde profil : $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de la sauvegarde')),
        );
      }
    }
  }

  /// Retourne à la page de login.
  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final login = _loginCtrl.text;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: CircleAvatar(
                radius: 38,
                backgroundColor: AppColors.ink,
                child: Text(
                  login.isEmpty ? '?' : login[0].toUpperCase(),
                  style: AppTheme.serif(32, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Center(child: Text(login, style: AppTheme.serif(26))),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'MON PROFIL',
                style: AppTheme.caps(color: AppColors.gold),
              ),
            ),
            const SizedBox(height: 32),
            Text('INFORMATIONS PERSONNELLES', style: AppTheme.caps()),
            const SizedBox(height: 14),
            TextField(
              controller: _loginCtrl,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Login'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordCtrl,
              obscureText: true,
              enableInteractiveSelection: false,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _birthdayCtrl,
              readOnly: true,
              onTap: _pickBirthday,
              decoration: const InputDecoration(
                labelText: 'Anniversaire',
                suffixIcon: Icon(Icons.calendar_today_outlined),
              ),
            ),
            const SizedBox(height: 24),
            Text('ADRESSE', style: AppTheme.caps()),
            const SizedBox(height: 14),
            TextField(
              controller: _addressCtrl,
              decoration: const InputDecoration(labelText: 'Adresse'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _zipCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Code postal'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _cityCtrl,
              decoration: const InputDecoration(labelText: 'Ville'),
            ),
            const SizedBox(height: 28),
            ElevatedButton(onPressed: _save, child: const Text('Valider')),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddClothingPage()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un vêtement'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _logout,
              child: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}
