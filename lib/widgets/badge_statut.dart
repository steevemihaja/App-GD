import 'package:flutter/material.dart';
import '../models/demande_collecte.dart';
import '../models/depot_sauvage.dart';

class BadgeStatut extends StatelessWidget {
  final String texte;
  final Color couleur;

  const BadgeStatut({super.key, required this.texte, required this.couleur});

  factory BadgeStatut.collecte(StatutCollecte statut) {
    final couleurs = {
      StatutCollecte.enAttente: Colors.orange,
      StatutCollecte.planifiee: Colors.blue,
      StatutCollecte.enCours: Colors.purple,
      StatutCollecte.terminee: Colors.green,
      StatutCollecte.annulee: Colors.red,
    };
    return BadgeStatut(texte: statutLabel(statut), couleur: couleurs[statut]!);
  }

  factory BadgeStatut.signalement(StatutSignalement statut) {
    final couleurs = {
      StatutSignalement.signale: Colors.orange,
      StatutSignalement.verifie: Colors.blue,
      StatutSignalement.traite: Colors.green,
      StatutSignalement.rejete: Colors.red,
    };
    return BadgeStatut(texte: statutSignalementLabel(statut), couleur: couleurs[statut]!);
  }

  factory BadgeStatut.gravite(GraviteDepot gravite) {
    final couleurs = {
      GraviteDepot.faible: Colors.green,
      GraviteDepot.moyenne: Colors.orange,
      GraviteDepot.elevee: Colors.red,
    };
    return BadgeStatut(texte: graviteLabel(gravite), couleur: couleurs[gravite]!);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: couleur.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texte,
        style: TextStyle(color: couleur, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
