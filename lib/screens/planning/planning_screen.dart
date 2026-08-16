import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/planning_provider.dart';
import '../../widgets/etat_widget.dart';
import 'formulaire_planning_screen.dart';

/// Planning des tournées de collecte, par zone et par agent.
/// Création/édition réservée aux agents et administrateurs.
class PlanningScreen extends StatefulWidget {
  const PlanningScreen({super.key});

  @override
  State<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends State<PlanningScreen> {
  final _rechercheCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<PlanningProvider>().charger(
            agentId: auth.estAgent ? auth.utilisateur?.id : null,
          );
    });
  }

  @override
  void dispose() {
    _rechercheCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final provider = context.watch<PlanningProvider>();
    final format = DateFormat('EEEE dd/MM à HH:mm', 'fr_FR');
    final peutGerer = auth.estAgent || auth.estAdmin;

    return Scaffold(
      appBar: AppBar(title: const Text('Planning des collectes')),
      floatingActionButton: peutGerer
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FormulairePlanningScreen()),
                );
                provider.charger();
              },
              icon: const Icon(Icons.add),
              label: const Text('Planifier'),
            )
          : null,
      body: Column(
        children: [
          if (peutGerer)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _rechercheCtrl,
                decoration: const InputDecoration(hintText: 'Rechercher une zone...', prefixIcon: Icon(Icons.search)),
                onChanged: provider.rechercher,
              ),
            ),
          Expanded(
            child: Builder(builder: (_) {
              if (provider.etat == EtatChargement.chargement) return const EtatChargementWidget();
              if (provider.etat == EtatChargement.erreur) {
                return EtatErreurWidget(message: provider.erreur ?? 'Erreur', onReessayer: provider.charger);
              }
              if (provider.plannings.isEmpty) {
                return const EtatVideWidget(message: 'Aucun créneau planifié.', icone: Icons.calendar_month_outlined);
              }
              return RefreshIndicator(
                onRefresh: provider.charger,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
                  itemCount: provider.plannings.length,
                  itemBuilder: (context, index) {
                    final p = provider.plannings[index];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.local_shipping_outlined)),
                        title: Text(p.zone, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '${format.format(p.dateHeure)}${p.vehicule.isNotEmpty ? '\nVéhicule: ${p.vehicule}' : ''}',
                        ),
                        isThreeLine: p.vehicule.isNotEmpty,
                        trailing: peutGerer
                            ? IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () async {
                                  await provider.supprimer(p.id!);
                                },
                              )
                            : null,
                        onTap: peutGerer
                            ? () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => FormulairePlanningScreen(planningExistant: p)),
                                );
                                provider.charger();
                              }
                            : null,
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
}
