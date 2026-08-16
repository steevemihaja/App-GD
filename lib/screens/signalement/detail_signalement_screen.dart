import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/depot_sauvage.dart';
import '../../providers/auth_provider.dart';
import '../../providers/depot_provider.dart';
import '../../widgets/badge_statut.dart';

class DetailSignalementScreen extends StatelessWidget {
  final DepotSauvage depot;
  const DetailSignalementScreen({super.key, required this.depot});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.read<DepotProvider>();
    final format = DateFormat('dd/MM/yyyy à HH:mm');
    final peutGerer = auth.estAgent || auth.estAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du signalement'),
        actions: [
          if (auth.estAdmin || auth.utilisateur?.id == depot.utilisateurId)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirme = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Supprimer ce signalement ?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
                    ],
                  ),
                );
                if (confirme == true) {
                  await provider.supprimer(depot.id!);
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
            if (depot.photoPath != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(depot.photoPath!), height: 200, width: double.infinity, fit: BoxFit.cover),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                BadgeStatut.gravite(depot.gravite),
                const SizedBox(width: 8),
                BadgeStatut.signalement(depot.statut),
              ],
            ),
            const SizedBox(height: 16),
            Text(depot.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            _ligneInfo(Icons.signpost_outlined, 'Adresse approximative',
                depot.adresseApproximative.isEmpty ? 'Non précisée' : depot.adresseApproximative),
            _ligneInfo(Icons.gps_fixed, 'Coordonnées GPS',
                '${depot.latitude.toStringAsFixed(5)}, ${depot.longitude.toStringAsFixed(5)}'),
            _ligneInfo(Icons.access_time, 'Signalé le', format.format(depot.dateSignalement)),
            const SizedBox(height: 16),
            if (peutGerer) ...[
              const Divider(),
              const Text('Traitement du signalement', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: StatutSignalement.values.map((s) {
                  return ChoiceChip(
                    label: Text(statutSignalementLabel(s)),
                    selected: depot.statut == s,
                    onSelected: (_) async {
                      await provider.changerStatut(depot.id!, s);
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
