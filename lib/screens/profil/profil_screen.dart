import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/utilisateur.dart';
import '../auth/connexion_screen.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  String _labelRole(RoleUtilisateur role) {
    switch (role) {
      case RoleUtilisateur.citoyen:
        return 'Citoyen';
      case RoleUtilisateur.agent:
        return 'Agent de collecte';
      case RoleUtilisateur.admin:
        return 'Administrateur';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final u = auth.utilisateur;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: u == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 44,
                    child: Text(
                      u.nom.isNotEmpty ? u.nom[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 32),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(child: Text(u.nom, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
                Center(
                  child: Chip(
                    label: Text(_labelRole(u.role)),
                    backgroundColor: Colors.green.shade50,
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Column(
                    children: [
                      ListTile(leading: const Icon(Icons.email_outlined), title: const Text('Email'), subtitle: Text(u.email)),
                      const Divider(height: 1),
                      ListTile(leading: const Icon(Icons.phone_outlined), title: const Text('Téléphone'), subtitle: Text(u.telephone)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700),
                  onPressed: () async {
                    await auth.deconnecter();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const ConnexionScreen()),
                        (route) => false,
                      );
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Se déconnecter'),
                ),
              ],
            ),
    );
  }
}
