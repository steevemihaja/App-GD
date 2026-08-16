import '../models/demande_collecte.dart';
import 'database_service.dart';

/// CRUD complet + recherche/filtrage pour les demandes de collecte.
class CollecteService {
  Future<int> creer(DemandeCollecte demande) async {
    final db = await DatabaseService.instance.database;
    final map = demande.toMap()..remove('id');
    return db.insert('demandes_collecte', map);
  }

  Future<List<DemandeCollecte>> listerToutes() async {
    final db = await DatabaseService.instance.database;
    final res = await db.query('demandes_collecte', orderBy: 'dateCreation DESC');
    return res.map((m) => DemandeCollecte.fromMap(m)).toList();
  }

  Future<List<DemandeCollecte>> listerParUtilisateur(int utilisateurId) async {
    final db = await DatabaseService.instance.database;
    final res = await db.query(
      'demandes_collecte',
      where: 'utilisateurId = ?',
      whereArgs: [utilisateurId],
      orderBy: 'dateCreation DESC',
    );
    return res.map((m) => DemandeCollecte.fromMap(m)).toList();
  }

  /// Recherche et filtrage combinés : texte libre (adresse/description),
  /// filtre par statut et par type de déchet.
  Future<List<DemandeCollecte>> rechercher({
    String texte = '',
    StatutCollecte? statut,
    TypeDechet? type,
    int? utilisateurId,
  }) async {
    final toutes = utilisateurId != null
        ? await listerParUtilisateur(utilisateurId)
        : await listerToutes();

    return toutes.where((d) {
      final matchTexte = texte.isEmpty ||
          d.adresse.toLowerCase().contains(texte.toLowerCase()) ||
          d.description.toLowerCase().contains(texte.toLowerCase());
      final matchStatut = statut == null || d.statut == statut;
      final matchType = type == null || d.typeDechet == type;
      return matchTexte && matchStatut && matchType;
    }).toList();
  }

  Future<int> modifier(DemandeCollecte demande) async {
    final db = await DatabaseService.instance.database;
    return db.update(
      'demandes_collecte',
      demande.toMap(),
      where: 'id = ?',
      whereArgs: [demande.id],
    );
  }

  Future<int> changerStatut(int id, StatutCollecte statut, {int? agentId}) async {
    final db = await DatabaseService.instance.database;
    final valeurs = <String, dynamic>{'statut': statut.name};
    if (agentId != null) valeurs['agentId'] = agentId;
    return db.update('demandes_collecte', valeurs, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> supprimer(int id) async {
    final db = await DatabaseService.instance.database;
    return db.delete('demandes_collecte', where: 'id = ?', whereArgs: [id]);
  }
}
