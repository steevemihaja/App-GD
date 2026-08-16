import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/utilisateur.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validateurs.dart';
import '../dashboard/dashboard_screen.dart';

class InscriptionScreen extends StatefulWidget {
  const InscriptionScreen({super.key});

  @override
  State<InscriptionScreen> createState() => _InscriptionScreenState();
}

class _InscriptionScreenState extends State<InscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telephoneCtrl = TextEditingController();
  final _motDePasseCtrl = TextEditingController();
  final _confirmationCtrl = TextEditingController();
  RoleUtilisateur _role = RoleUtilisateur.citoyen;

  @override
  void dispose() {
    _nomCtrl.dispose();
    _emailCtrl.dispose();
    _telephoneCtrl.dispose();
    _motDePasseCtrl.dispose();
    _confirmationCtrl.dispose();
    super.dispose();
  }

  Future<void> _sInscrire() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final succes = await auth.inscrire(
      nom: _nomCtrl.text,
      email: _emailCtrl.text,
      motDePasse: _motDePasseCtrl.text,
      telephone: _telephoneCtrl.text,
      role: _role,
    );
    if (succes && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.messageErreur ?? "Erreur lors de l'inscription")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nomCtrl,
                  decoration: const InputDecoration(labelText: 'Nom complet', prefixIcon: Icon(Icons.person_outline)),
                  validator: (v) => Validateurs.champObligatoire(v, champ: 'Le nom'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                  validator: Validateurs.email,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _telephoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Téléphone', prefixIcon: Icon(Icons.phone_outlined)),
                  validator: Validateurs.telephone,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<RoleUtilisateur>(
                  initialValue: _role,
                  decoration: const InputDecoration(labelText: 'Rôle', prefixIcon: Icon(Icons.badge_outlined)),
                  items: const [
                    DropdownMenuItem(value: RoleUtilisateur.citoyen, child: Text('Citoyen')),
                    DropdownMenuItem(value: RoleUtilisateur.agent, child: Text('Agent de collecte')),
                  ],
                  onChanged: (v) => setState(() => _role = v ?? RoleUtilisateur.citoyen),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _motDePasseCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Mot de passe', prefixIcon: Icon(Icons.lock_outline)),
                  validator: Validateurs.motDePasse,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirmationCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Confirmer le mot de passe', prefixIcon: Icon(Icons.lock_outline)),
                  validator: (v) => Validateurs.confirmationMotDePasse(v, _motDePasseCtrl.text),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: auth.etat == EtatAuth.chargement ? null : _sInscrire,
                  child: auth.etat == EtatAuth.chargement
                      ? const SizedBox(
                          height: 20, width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("S'inscrire"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
