import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/utilisateur.dart';
import 'database_service.dart';

/// Gère l'inscription, la connexion, la session et les rôles.
/// La session est persistée localement via SharedPreferences (id utilisateur).
class AuthService {
  static const _cleSessionId = 'session_utilisateur_id';

  String hashMotDePasse(String motDePasse) {
    final bytes = utf8.encode(motDePasse);
    return sha256.convert(bytes).toString();
  }

  Future<Utilisateur> inscrire({
    required String nom,
    required String email,
    required String motDePasse,
    required String telephone,
    RoleUtilisateur role = RoleUtilisateur.citoyen,
  }) async {
    final db = await DatabaseService.instance.database;

    final existants = await db.query(
      'utilisateurs',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    if (existants.isNotEmpty) {
      throw Exception('Un compte existe déjà avec cet email.');
    }

    final utilisateur = Utilisateur(
      nom: nom.trim(),
      email: email.trim().toLowerCase(),
      motDePasseHash: hashMotDePasse(motDePasse),
      telephone: telephone.trim(),
      role: role,
    );

    final id = await db.insert('utilisateurs', utilisateur.toMap()..remove('id'));
    return utilisateur.copyWith(id: id);
  }

  Future<Utilisateur> connecter(String email, String motDePasse) async {
    final db = await DatabaseService.instance.database;
    final resultats = await db.query(
      'utilisateurs',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );

    if (resultats.isEmpty) {
      throw Exception('Aucun compte trouvé pour cet email.');
    }

    final utilisateur = Utilisateur.fromMap(resultats.first);
    if (utilisateur.motDePasseHash != hashMotDePasse(motDePasse)) {
      throw Exception('Mot de passe incorrect.');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cleSessionId, utilisateur.id!);

    return utilisateur;
  }

  Future<void> deconnecter() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cleSessionId);
  }

  Future<Utilisateur?> utilisateurConnecte() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_cleSessionId);
    if (id == null) return null;

    final db = await DatabaseService.instance.database;
    final resultats = await db.query('utilisateurs', where: 'id = ?', whereArgs: [id]);
    if (resultats.isEmpty) return null;
    return Utilisateur.fromMap(resultats.first);
  }

  Future<List<Utilisateur>> listerAgents() async {
    final db = await DatabaseService.instance.database;
    final resultats = await db.query('utilisateurs', where: 'role = ?', whereArgs: ['agent']);
    return resultats.map((m) => Utilisateur.fromMap(m)).toList();
  }
}
