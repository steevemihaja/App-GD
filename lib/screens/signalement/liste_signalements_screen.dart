import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/depot_provider.dart';
import '../../models/depot_sauvage.dart';
import '../../widgets/badge_statut.dart';
import '../../widgets/etat_widget.dart';
import 'formulaire_signalement_screen.dart';
import 'detail_signalement_screen.dart';

class ListeSignalementsScreen extends StatefulWidget {
  const ListeSignalementsScreen({super.key});

  @override
  State<ListeSignalementsScreen> createState() => _ListeSignalementsScreenState();
}

class _ListeSignalementsScreenState extends State<ListeSignalementsScreen> {
  final _rechercheCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<DepotProvider>().charger());
  }

  @override
  void dispose() {
    _rechercheCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DepotProvider>();
    final format = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Dépôts sauvages signalés')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const FormulaireSignalementScreen()),
          );
          provider.charger();
        },
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Signaler'),
        backgroundColor: Colors.orange.shade800,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _rechercheCtrl,
              decoration: const InputDecoration(
                hintText: 'Rechercher un signalement...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) {
                provider.appliquerFiltres(texte: v);
                provider.charger();
              },
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chipGravite(null, 'Toutes gravités', provider),
                for (final g in GraviteDepot.values) _chipGravite(g, graviteLabel(g), provider),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Builder(builder: (_) {
              if (provider.etat == EtatChargement.chargement) return const EtatChargementWidget();
              if (provider.etat == EtatChargement.erreur) {
                return EtatErreurWidget(message: provider.erreur ?? 'Erreur', onReessayer: provider.charger);
              }
              if (provider.depots.isEmpty) {
                return const EtatVideWidget(message: 'Aucun dépôt sauvage signalé.', icone: Icons.report_off_outlined);
              }
              return RefreshIndicator(
                onRefresh: provider.charger,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: provider.depots.length,
                  itemBuilder: (context, index) {
                    final depot = provider.depots[index];
                    return Card(
                      child: ListTile(
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => DetailSignalementScreen(depot: depot)),
                          );
                          provider.charger();
                        },
                        leading: CircleAvatar(
                          backgroundColor: Colors.orange.shade50,
                          child: const Icon(Icons.warning_amber_outlined, color: Colors.orange),
                        ),
                        title: Text(depot.description, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text('Signalé le ${format.format(depot.dateSignalement)}', style: const TextStyle(fontSize: 12)),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            BadgeStatut.gravite(depot.gravite),
                            const SizedBox(height: 4),
                            BadgeStatut.signalement(depot.statut),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _chipGravite(GraviteDepot? gravite, String label, DepotProvider provider) {
    final selectionne = provider.filtreGravite == gravite;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selectionne,
        onSelected: (_) {
          provider.appliquerFiltres(gravite: gravite, reinitialiserGravite: gravite == null);
          provider.charger();
        },
      ),
    );
  }
}
