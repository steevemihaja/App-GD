import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validateurs.dart';
import '../../utils/theme.dart';
import 'inscription_screen.dart';
import '../dashboard/dashboard_screen.dart';

class ConnexionScreen extends StatefulWidget {
  const ConnexionScreen({super.key});

  @override
  State<ConnexionScreen> createState() => _ConnexionScreenState();
}

class _ConnexionScreenState extends State<ConnexionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _motDePasseCtrl = TextEditingController();
  bool _masquerMotDePasse = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _motDePasseCtrl.dispose();
    super.dispose();
  }

  Future<void> _seConnecter() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final succes = await auth.connecter(_emailCtrl.text, _motDePasseCtrl.text);
    if (succes && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.messageErreur ?? 'Erreur de connexion')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  const Icon(Icons.recycling, size: 72, color: AppCouleurs.vertPrincipal),
                  const SizedBox(height: 12),
                  const Text(
                    'EcoDéchets',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppCouleurs.vertPrincipal),
                  ),
                  const Text(
                    'Collecte et gestion des déchets',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppCouleurs.grisTexte),
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                    validator: Validateurs.email,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _motDePasseCtrl,
                    obscureText: _masquerMotDePasse,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_masquerMotDePasse ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _masquerMotDePasse = !_masquerMotDePasse),
                      ),
                    ),
                    validator: Validateurs.motDePasse,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: auth.etat == EtatAuth.chargement ? null : _seConnecter,
                    child: auth.etat == EtatAuth.chargement
                        ? const SizedBox(
                            height: 20, width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Se connecter'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const InscriptionScreen()),
                    ),
                    child: const Text("Pas encore de compte ? S'inscrire"),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Compte admin de démo : admin@ecodechets.mg / admin123',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
