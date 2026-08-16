import '../models/depot_sauvage.dart';
import 'database_service.dart';

class DepotService {
  Future<int> creer(DepotSauvage depot) async {
    final db = await DatabaseService.instance.database;
    final map = depot.toMap()..remove('id');
    return db.insert('depots_sauvages', map);
  }

  Future<List<DepotSauvage>> listerTous() async {
    final db = await DatabaseService.instance.database;
    final res = await db.query('depots_sauvages', orderBy: 'dateSignalement DESC');
    return res.map((m) => DepotSauvage.fromMap(m)).toList();
  }

  Future<List<DepotSauvage>> listerParUtilisateur(int utilisateurId) async {
    final db = await DatabaseService.instance.database;
    final res = await db.query(
      'depots_sauvages',
      where: 'utilisateurId = ?',
      whereArgs: [utilisateurId],
      orderBy: 'dateSignalement DESC',
    );
    return res.map((m) => DepotSauvage.fromMap(m)).toList();
  }

  Future<List<DepotSauvage>> rechercher({
    String texte = '',
    GraviteDepot? gravite,
    StatutSignalement? statut,
  }) async {
    final tous = await listerTous();
    return tous.where((d) {
      final matchTexte = texte.isEmpty ||
          d.description.toLowerCase().contains(texte.toLowerCase()) ||
          d.adresseApproximative.toLowerCase().contains(texte.toLowerCase());
      final matchGravite = gravite == null || d.gravite == gravite;
      final matchStatut = statut == null || d.statut == statut;
      return matchTexte && matchGravite && matchStatut;
    }).toList();
  }

  Future<int> modifier(DepotSauvage depot) async {
    final db = await DatabaseService.instance.database;
    return db.update('depots_sauvages', depot.toMap(), where: 'id = ?', whereArgs: [depot.id]);
  }

  Future<int> changerStatut(int id, StatutSignalement statut) async {
    final db = await DatabaseService.instance.database;
    return db.update(
      'depots_sauvages',
      {'statut': statut.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> supprimer(int id) async {
    final db = await DatabaseService.instance.database;
    return db.delete('depots_sauvages', where: 'id = ?', whereArgs: [id]);
  }
}
