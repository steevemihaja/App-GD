import 'package:flutter/foundation.dart';
import '../models/planning_collecte.dart';
import '../services/planning_service.dart';
import 'collecte_provider.dart';
export 'collecte_provider.dart' show EtatChargement;

class PlanningProvider extends ChangeNotifier {
  final PlanningService _service = PlanningService();

  List<PlanningCollecte> plannings = [];
  EtatChargement etat = EtatChargement.initial;
  String? erreur;
  String texteRecherche = '';

  Future<void> charger({int? agentId}) async {
    etat = EtatChargement.chargement;
    notifyListeners();
    try {
      plannings = agentId != null
          ? await _service.listerParAgent(agentId)
          : await _service.rechercher(texte: texteRecherche);
      etat = EtatChargement.succes;
    } catch (e) {
      erreur = e.toString();
      etat = EtatChargement.erreur;
    }
    notifyListeners();
  }

  Future<bool> creer(PlanningCollecte planning) async {
    try {
      await _service.creer(planning);
      await charger();
      return true;
    } catch (e) {
      erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> modifier(PlanningCollecte planning) async {
    try {
      await _service.modifier(planning);
      await charger();
      return true;
    } catch (e) {
      erreur = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> supprimer(int id) async {
    await _service.supprimer(id);
    await charger();
  }

  void rechercher(String texte) {
    texteRecherche = texte;
    charger();
  }
}
