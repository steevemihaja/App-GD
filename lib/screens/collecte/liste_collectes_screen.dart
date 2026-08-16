import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/collecte_provider.dart';
import '../../models/demande_collecte.dart';
import '../../widgets/badge_statut.dart';
import '../../widgets/etat_widget.dart';
import 'formulaire_collecte_screen.dart';
import 'detail_collecte_screen.dart';

class ListeCollectesScreen extends StatefulWidget {
  const ListeCollectesScreen({super.key});

  @override
  State<ListeCollectesScreen> createState() => _ListeCollectesScreenState();
}

class _ListeCollectesScreenState extends State<ListeCollectesScreen> {
  final _rechercheCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _charger());
  }

  Future<void> _charger() async {
    final auth = context.read<AuthProvider>();
    final provider = context.read<CollecteProvider>();
    await provider.charger(utilisateurId: auth.estCitoyen ? auth.utilisateur?.id : null);
  }

  @override
  void dispose() {
    _rechercheCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CollecteProvider>();
    final format = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(title: const Text('Demandes de collecte')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const FormulaireCollecteScreen()),
          );
          _charger();
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle demande'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _rechercheCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher par adresse ou description...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _rechercheCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _rechercheCtrl.clear();
                          provider.appliquerFiltres(texte: '');
                          _charger();
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                provider.appliquerFiltres(texte: v);
                _charger();
              },
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chipFiltreStatut(null, 'Tous', provider),
                for (final s in StatutCollecte.values) _chipFiltreStatut(s, statutLabel(s), provider),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Builder(builder: (_) {
              if (provider.etat == EtatChargement.chargement) return const EtatChargementWidget();
              if (provider.etat == EtatChargement.erreur) {
                return EtatErreurWidget(message: provider.erreur ?? 'Erreur', onReessayer: _charger);
              }
              if (provider.demandes.isEmpty) {
                return const EtatVideWidget(
                  message: 'Aucune demande de collecte pour le moment.',
                  icone: Icons.local_shipping_outlined,
                );
              }
              return RefreshIndicator(
                onRefresh: _charger,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: provider.demandes.length,
                  itemBuilder: (context, index) {
                    final d = provider.demandes[index];
                    return Card(
                      child: ListTile(
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => DetailCollecteScreen(demande: d)),
                          );
                          _charger();
                        },
                        leading: const CircleAvatar(child: Icon(Icons.delete_outline)),
                        title: Text(typeDechetLabel(d.typeDechet), style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.adresse, maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Souhaitée le ${format.format(d.dateSouhaitee)}', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        trailing: BadgeStatut.collecte(d.statut),
                        isThreeLine: true,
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

  Widget _chipFiltreStatut(StatutCollecte? statut, String label, CollecteProvider provider) {
    final selectionne = provider.filtreStatut == statut;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selectionne,
        onSelected: (_) {
          provider.appliquerFiltres(statut: statut, reinitialiserStatut: statut == null);
          _charger();
        },
      ),
    );
  }
}
