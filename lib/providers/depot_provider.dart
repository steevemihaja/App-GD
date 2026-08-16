import 'package:flutter/foundation.dart';
import '../models/depot_sauvage.dart';
import '../services/depot_service.dart';
import '../services/notification_service.dart';
import 'collecte_provider.dart';
export 'collecte_provider.dart' show EtatChargement;

class DepotProvider extends ChangeNotifier {
  final DepotService _service = DepotService();

  List<DepotSauvage> depots = [];
  EtatChargement etat = EtatChargement.initial;
  String? erreur;

  String texteRecherche = '';
  GraviteDepot? filtreGravite;
  StatutSignalement? filtreStatut;

  Future<void> charger() async {
    etat = EtatChargement.chargement;
    notifyListeners();
    try {
      depots = await _service.rechercher(
        texte: texteRecherche,
        gravite: filtreGravite,
        statut: filtreStatut,
      );
      etat = EtatChargement.succes;
    } catch (e) {
      erreur = e.toString();
      etat = EtatChargement.erreur;
    }
    notifyListeners();
  }

  Future<bool> signaler(DepotSauvage depot) async {
    try {
      await _service.creer(depot);
      await NotificationService.instance.afficherNotification(
        titre: 'Signalement envoyé',
        corps: 'Merci ! Votre signalement de dépôt sauvage a été enregistré.',
      );
      await charger();
      return true;
    } catch (e) {
      erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> changerStatut(int id, StatutSignalement statut) async {
    await _service.changerStatut(id, statut);
    await charger();
  }

  Future<void> supprimer(int id) async {
    await _service.supprimer(id);
    await charger();
  }

  void appliquerFiltres({
    String? texte,
    GraviteDepot? gravite,
    StatutSignalement? statut,
    bool reinitialiserGravite = false,
    bool reinitialiserStatut = false,
  }) {
    if (texte != null) texteRecherche = texte;
    filtreGravite = reinitialiserGravite ? null : (gravite ?? filtreGravite);
    filtreStatut = reinitialiserStatut ? null : (statut ?? filtreStatut);
    notifyListeners();
  }

  int get total => depots.length;
  int get nonTraites => depots.where((d) => d.statut != StatutSignalement.traite).length;
}
