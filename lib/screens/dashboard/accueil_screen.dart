import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/auth_provider.dart';
import '../../providers/collecte_provider.dart';
import '../../providers/depot_provider.dart';
import '../../utils/theme.dart';
import '../../widgets/carte_statistique.dart';
import '../collecte/formulaire_collecte_screen.dart';
import '../signalement/formulaire_signalement_screen.dart';

/// Tableau de bord : statistiques globales (ou personnelles selon le rôle)
/// et accès rapide aux actions principales.
class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _charger());
  }

  Future<void> _charger() async {
    final auth = context.read<AuthProvider>();
    final collecteProvider = context.read<CollecteProvider>();
    final depotProvider = context.read<DepotProvider>();
    final estCitoyen = auth.estCitoyen;
    await collecteProvider.charger(
      utilisateurId: estCitoyen ? auth.utilisateur?.id : null,
    );
    await depotProvider.charger();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final collecteProvider = context.watch<CollecteProvider>();
    final depotProvider = context.watch<DepotProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Tableau de bord')),
      body: RefreshIndicator(
        onRefresh: _charger,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bonjour, ${auth.utilisateur?.nom.split(' ').first ?? ''} 👋',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('Voici un aperçu de votre activité', style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 20),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  CarteStatistique(
                    titre: 'Demandes totales',
                    valeur: '${collecteProvider.total}',
                    icone: Icons.local_shipping,
                    couleur: AppCouleurs.vertPrincipal,
                  ),
                  CarteStatistique(
                    titre: 'En attente',
                    valeur: '${collecteProvider.enAttente}',
                    icone: Icons.hourglass_empty,
                    couleur: Colors.orange,
                  ),
                  CarteStatistique(
                    titre: 'En cours',
                    valeur: '${collecteProvider.enCours}',
                    icone: Icons.autorenew,
                    couleur: Colors.purple,
                  ),
                  CarteStatistique(
                    titre: 'Dépôts signalés',
                    valeur: '${depotProvider.total}',
                    icone: Icons.report_problem,
                    couleur: AppCouleurs.orangeAlerte,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (collecteProvider.total > 0) ...[
                const Text('Répartition des collectes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 180,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 3,
                      centerSpaceRadius: 36,
                      sections: [
                        PieChartSectionData(
                          value: collecteProvider.enAttente.toDouble().clamp(0.001, double.infinity),
                          color: Colors.orange,
                          title: '${collecteProvider.enAttente}',
                          radius: 50,
                        ),
                        PieChartSectionData(
                          value: collecteProvider.enCours.toDouble().clamp(0.001, double.infinity),
                          color: Colors.purple,
                          title: '${collecteProvider.enCours}',
                          radius: 50,
                        ),
                        PieChartSectionData(
                          value: collecteProvider.terminees.toDouble().clamp(0.001, double.infinity),
                          color: Colors.green,
                          title: '${collecteProvider.terminees}',
                          radius: 50,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
              const Text('Actions rapides', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FormulaireCollecteScreen()),
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('Demander\nune collecte', textAlign: TextAlign.center),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const FormulaireSignalementScreen()),
                      ),
                      icon: const Icon(Icons.warning_amber_outlined),
                      label: const Text('Signaler un\ndépôt sauvage', textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
