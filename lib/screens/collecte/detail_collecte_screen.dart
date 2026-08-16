import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/demande_collecte.dart';
import '../../providers/auth_provider.dart';
import '../../providers/collecte_provider.dart';
import '../../widgets/badge_statut.dart';
import 'formulaire_collecte_screen.dart';

/// Détail d'une demande de collecte : informations complètes et,
/// pour les agents/admin, mise à jour du statut (suivi de collecte).
class DetailCollecteScreen extends StatelessWidget {
  final DemandeCollecte demande;
  const DetailCollecteScreen({super.key, required this.demande});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.read<CollecteProvider>();
    final format = DateFormat('dd/MM/yyyy à HH:mm');
    final peutGerer = auth.estAgent || auth.estAdmin;
    final peutModifier = auth.utilisateur?.id == demande.utilisateurId &&
        demande.statut == StatutCollecte.enAttente;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la demande'),
        actions: [
          if (peutModifier)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => FormulaireCollecteScreen(demandeExistante: demande)),
              ),
            ),
          if (peutModifier || auth.estAdmin)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirme = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Supprimer la demande ?'),
                    content: const Text('Cette action est irréversible.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
                    ],
                  ),
                );
                if (confirme == true) {
                  await provider.supprimerDemande(demande.id!, utilisateurId: demande.utilisateurId);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(typeDechetLabel(demande.typeDechet), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                BadgeStatut.collecte(demande.statut),
              ],
            ),
            const SizedBox(height: 16),
            _ligneInfo(Icons.location_on_outlined, 'Adresse', demande.adresse),
            if (demande.latitude != null)
              _ligneInfo(Icons.gps_fixed, 'Coordonnées GPS',
                  '${demande.latitude!.toStringAsFixed(5)}, ${demande.longitude!.toStringAsFixed(5)}'),
            _ligneInfo(Icons.calendar_today_outlined, 'Date souhaitée', DateFormat('dd/MM/yyyy').format(demande.dateSouhaitee)),
            _ligneInfo(Icons.access_time, 'Créée le', format.format(demande.dateCreation)),
            if (demande.description.isNotEmpty)
              _ligneInfo(Icons.notes_outlined, 'Description', demande.description),
            const SizedBox(height: 24),
            if (peutGerer) ...[
              const Divider(),
              const SizedBox(height: 8),
              const Text('Suivi de la collecte', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: StatutCollecte.values.map((s) {
                  return ChoiceChip(
                    label: Text(statutLabel(s)),
                    selected: demande.statut == s,
                    onSelected: (_) async {
                      await provider.changerStatut(demande.id!, s, agentId: auth.utilisateur?.id);
                      if (context.mounted) Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _ligneInfo(IconData icone, String titre, String valeur) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titre, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                Text(valeur, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
