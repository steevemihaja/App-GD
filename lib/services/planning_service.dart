import '../models/planning_collecte.dart';
import 'database_service.dart';

class PlanningService {
  Future<int> creer(PlanningCollecte planning) async {
    final db = await DatabaseService.instance.database;
    final map = planning.toMap()..remove('id');
    return db.insert('plannings', map);
  }

  Future<List<PlanningCollecte>> listerTous() async {
    final db = await DatabaseService.instance.database;
    final res = await db.query('plannings', orderBy: 'dateHeure ASC');
    return res.map((m) => PlanningCollecte.fromMap(m)).toList();
  }

  Future<List<PlanningCollecte>> listerParAgent(int agentId) async {
    final db = await DatabaseService.instance.database;
    final res = await db.query(
      'plannings',
      where: 'agentId = ?',
      whereArgs: [agentId],
      orderBy: 'dateHeure ASC',
    );
    return res.map((m) => PlanningCollecte.fromMap(m)).toList();
  }

  Future<List<PlanningCollecte>> rechercher({String texte = ''}) async {
    final tous = await listerTous();
    if (texte.isEmpty) return tous;
    return tous
        .where((p) => p.zone.toLowerCase().contains(texte.toLowerCase()))
        .toList();
  }

  Future<int> modifier(PlanningCollecte planning) async {
    final db = await DatabaseService.instance.database;
    return db.update('plannings', planning.toMap(), where: 'id = ?', whereArgs: [planning.id]);
  }

  Future<int> supprimer(int id) async {
    final db = await DatabaseService.instance.database;
    return db.delete('plannings', where: 'id = ?', whereArgs: [id]);
  }
}
