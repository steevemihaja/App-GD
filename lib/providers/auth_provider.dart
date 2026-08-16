import 'package:flutter/foundation.dart';
import '../models/utilisateur.dart';
import '../services/auth_service.dart';

enum EtatAuth { initial, chargement, connecte, deconnecte, erreur }

/// Gère l'état d'authentification global de l'application.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  EtatAuth etat = EtatAuth.initial;
  Utilisateur? utilisateur;
  String? messageErreur;

  Future<void> verifierSession() async {
    etat = EtatAuth.chargement;
    notifyListeners();
    try {
      final u = await _authService.utilisateurConnecte();
      utilisateur = u;
      etat = u != null ? EtatAuth.connecte : EtatAuth.deconnecte;
    } catch (e) {
      etat = EtatAuth.deconnecte;
    }
    notifyListeners();
  }

  Future<bool> connecter(String email, String motDePasse) async {
    etat = EtatAuth.chargement;
    messageErreur = null;
    notifyListeners();
    try {
      utilisateur = await _authService.connecter(email, motDePasse);
      etat = EtatAuth.connecte;
      notifyListeners();
      return true;
    } catch (e) {
      messageErreur = e.toString().replaceFirst('Exception: ', '');
      etat = EtatAuth.erreur;
      notifyListeners();
      return false;
    }
  }

  Future<bool> inscrire({
    required String nom,
    required String email,
    required String motDePasse,
    required String telephone,
    RoleUtilisateur role = RoleUtilisateur.citoyen,
  }) async {
    etat = EtatAuth.chargement;
    messageErreur = null;
    notifyListeners();
    try {
      utilisateur = await _authService.inscrire(
        nom: nom,
        email: email,
        motDePasse: motDePasse,
        telephone: telephone,
        role: role,
      );
      etat = EtatAuth.connecte;
      notifyListeners();
      return true;
    } catch (e) {
      messageErreur = e.toString().replaceFirst('Exception: ', '');
      etat = EtatAuth.erreur;
      notifyListeners();
      return false;
    }
  }

  Future<void> deconnecter() async {
    await _authService.deconnecter();
    utilisateur = null;
    etat = EtatAuth.deconnecte;
    notifyListeners();
  }

  bool get estAdmin => utilisateur?.role == RoleUtilisateur.admin;
  bool get estAgent => utilisateur?.role == RoleUtilisateur.agent;
  bool get estCitoyen => utilisateur?.role == RoleUtilisateur.citoyen;
}
