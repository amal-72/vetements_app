import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _loginCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _passwordFocus = FocusNode();
  final _auth = AuthService();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    if (_loading) return;
    final empty = _loginCtrl.text.trim().isEmpty || _passwordCtrl.text.isEmpty;

    setState(() {
      _loading = true;
      _error = null;
    });
    final user = await _auth.signIn(_loginCtrl.text, _passwordCtrl.text);
    if (!mounted) return;

    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomePage(user: user)),
      );
      return;
    }
    setState(() {
      _loading = false;
      _error = empty
          ? 'Renseignez votre login et votre mot de passe.'
          : 'Login ou mot de passe incorrect.';
    });
  }

  /// Panneau de marque affiché sur les grands écrans.
  Widget _brandPanel() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ink, Color(0xFF2A2622)],
        ),
      ),
      child: Stack(
        children: [
          // Lettre en filigrane
          Positioned(
            right: -30,
            bottom: -90,
            child: Text(
              kAppName[0],
              style: AppTheme.serif(
                420,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(56),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 48, height: 2, color: AppColors.gold),
                const SizedBox(height: 28),
                Text(
                  "L'élégance,\nau quotidien.",
                  style: AppTheme.serif(46, color: Colors.white, height: 1.15),
                ),
                const SizedBox(height: 22),
                Text(
                  'PIÈCES INTEMPORELLES  •  SÉLECTION EXCLUSIVE',
                  style: AppTheme.caps(size: 11, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Petit monogramme affiché au-dessus du formulaire.
  Widget _monogram() {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.ink, width: 1.4),
      ),
      child: Text(kAppName[0], style: AppTheme.serif(26)),
    );
  }

  Widget _errorBox() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFBEDEA),
        border: Border.all(color: const Color(0xFFE5B8B0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 18, color: Color(0xFFB3261E)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _error!,
              style: const TextStyle(color: Color(0xFFB3261E), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _form() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _monogram(),
        const SizedBox(height: 28),
        Text('Bienvenue', style: AppTheme.serif(38)),
        const SizedBox(height: 8),
        const Text(
          'Connectez-vous pour accéder à la collection.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 32),
        if (_error != null) _errorBox(),
        TextField(
          controller: _loginCtrl,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _passwordFocus.requestFocus(),
          decoration: const InputDecoration(
            labelText: 'Login',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _passwordCtrl,
          focusNode: _passwordFocus,
          obscureText: true,
          onSubmitted: (_) => _onLogin(),
          decoration: const InputDecoration(
            labelText: 'Password',
            prefixIcon: Icon(Icons.lock_outline),
          ),
        ),
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: _loading ? null : _onLogin,
          child: _loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Se connecter'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      appBar: AppBar(title: const Text(kAppName)),
      body: Row(
        children: [
          if (wide) Expanded(child: _brandPanel()),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  // Apparition en fondu avec léger glissement
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOut,
                    builder: (context, t, child) => Opacity(
                      opacity: t,
                      child: Transform.translate(
                        offset: Offset(0, (1 - t) * 16),
                        child: child,
                      ),
                    ),
                    child: _form(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
