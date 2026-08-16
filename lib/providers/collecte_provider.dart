import 'package:flutter/foundation.dart';
import '../models/demande_collecte.dart';
import '../services/collecte_service.dart';
import '../services/notification_service.dart';

enum EtatChargement { initial, chargement, succes, erreur }

class CollecteProvider extends ChangeNotifier {
  final CollecteService _service = CollecteService();

  List<DemandeCollecte> demandes = [];
  EtatChargement etat = EtatChargement.initial;
  String? erreur;

  // Filtres actifs
  String texteRecherche = '';
  StatutCollecte? filtreStatut;
  TypeDechet? filtreType;

  Future<void> charger({int? utilisateurId}) async {
    etat = EtatChargement.chargement;
    notifyListeners();
    try {
      demandes = await _service.rechercher(
        texte: texteRecherche,
        statut: filtreStatut,
        type: filtreType,
        utilisateurId: utilisateurId,
      );
      etat = EtatChargement.succes;
    } catch (e) {
      erreur = e.toString();
      etat = EtatChargement.erreur;
    }
    notifyListeners();
  }

  Future<bool> creerDemande(DemandeCollecte demande) async {
    try {
      await _service.creer(demande);
      await NotificationService.instance.afficherNotification(
        titre: 'Demande envoyée',
        corps: 'Votre demande de collecte a été enregistrée avec succès.',
      );
      await charger(utilisateurId: demande.utilisateurId);
      return true;
    } catch (e) {
      erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> modifierDemande(DemandeCollecte demande) async {
    try {
      await _service.modifier(demande);
      await charger(utilisateurId: demande.utilisateurId);
      return true;
    } catch (e) {
      erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> changerStatut(int id, StatutCollecte statut, {int? agentId}) async {
    await _service.changerStatut(id, statut, agentId: agentId);
    await NotificationService.instance.afficherNotification(
      titre: 'Suivi de collecte',
      corps: 'Statut mis à jour : ${statutLabel(statut)}',
    );
    await charger();
  }

  Future<void> supprimerDemande(int id, {int? utilisateurId}) async {
    await _service.supprimer(id);
    await charger(utilisateurId: utilisateurId);
  }

  void appliquerFiltres({
    String? texte,
    StatutCollecte? statut,
    TypeDechet? type,
    bool reinitialiserStatut = false,
    bool reinitialiserType = false,
  }) {
    if (texte != null) texteRecherche = texte;
    if (reinitialiserStatut) {
      filtreStatut = null;
    } else if (statut != null) {
      filtreStatut = statut;
    }
    if (reinitialiserType) {
      filtreType = null;
    } else if (type != null) {
      filtreType = type;
    }
    notifyListeners();
  }

  // Statistiques pour le tableau de bord
  int get total => demandes.length;
  int get enAttente => demandes.where((d) => d.statut == StatutCollecte.enAttente).length;
  int get enCours => demandes.where((d) => d.statut == StatutCollecte.enCours).length;
  int get terminees => demandes.where((d) => d.statut == StatutCollecte.terminee).length;
}
