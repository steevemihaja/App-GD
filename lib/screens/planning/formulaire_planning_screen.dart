import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/planning_collecte.dart';
import '../../models/utilisateur.dart';
import '../../providers/planning_provider.dart';
import '../../services/auth_service.dart';
import '../../utils/validateurs.dart';

class FormulairePlanningScreen extends StatefulWidget {
  final PlanningCollecte? planningExistant;
  const FormulairePlanningScreen({super.key, this.planningExistant});

  @override
  State<FormulairePlanningScreen> createState() => _FormulairePlanningScreenState();
}

class _FormulairePlanningScreenState extends State<FormulairePlanningScreen> {
  final _formKey = GlobalKey<FormState>();
  final _zoneCtrl = TextEditingController();
  final _vehiculeCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _authService = AuthService();

  DateTime _dateHeure = DateTime.now().add(const Duration(days: 1));
  Utilisateur? _agentSelectionne;
  List<Utilisateur> _agents = [];
  bool get _modeEdition => widget.planningExistant != null;

  @override
  void initState() {
    super.initState();
    if (_modeEdition) {
      final p = widget.planningExistant!;
      _zoneCtrl.text = p.zone;
      _vehiculeCtrl.text = p.vehicule;
      _notesCtrl.text = p.notes;
      _dateHeure = p.dateHeure;
    }
    _chargerAgents();
  }

  Future<void> _chargerAgents() async {
    final agents = await _authService.listerAgents();
    setState(() {
      _agents = agents;
      if (_modeEdition) {
        _agentSelectionne = agents.where((a) => a.id == widget.planningExistant!.agentId).firstOrNull;
      }
    });
  }

  @override
  void dispose() {
    _zoneCtrl.dispose();
    _vehiculeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _choisirDateHeure() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateHeure,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
    );
    if (date == null || !mounted) return;
    final heure = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_dateHeure));
    if (heure == null) return;
    setState(() {
      _dateHeure = DateTime(date.year, date.month, date.day, heure.hour, heure.minute);
    });
  }

  Future<void> _soumettre() async {
    if (!_formKey.currentState!.validate()) return;
    if (_agentSelectionne == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un agent.')),
      );
      return;
    }

    final provider = context.read<PlanningProvider>();
    final planning = PlanningCollecte(
      id: widget.planningExistant?.id,
      zone: _zoneCtrl.text.trim(),
      dateHeure: _dateHeure,
      agentId: _agentSelectionne!.id!,
      vehicule: _vehiculeCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      demandeIds: widget.planningExistant?.demandeIds ?? const [],
    );

    final succes = _modeEdition ? await provider.modifier(planning) : await provider.creer(planning);
    if (succes && mounted) {
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.erreur ?? 'Erreur lors de l\'enregistrement')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeEdition ? 'Modifier le créneau' : 'Nouveau créneau de collecte')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _zoneCtrl,
                decoration: const InputDecoration(labelText: 'Zone / Quartier', prefixIcon: Icon(Icons.map_outlined)),
                validator: (v) => Validateurs.champObligatoire(v, champ: 'La zone'),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _choisirDateHeure,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Date et heure', prefixIcon: Icon(Icons.event_outlined)),
                  child: Text(DateFormat('dd/MM/yyyy HH:mm').format(_dateHeure)),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<Utilisateur>(
                initialValue: _agentSelectionne,
                decoration: const InputDecoration(labelText: 'Agent assigné', prefixIcon: Icon(Icons.engineering_outlined)),
                items: _agents.map((a) => DropdownMenuItem(value: a, child: Text(a.nom))).toList(),
                onChanged: (v) => setState(() => _agentSelectionne = v),
                hint: _agents.isEmpty ? const Text('Aucun agent inscrit') : const Text('Sélectionner un agent'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _vehiculeCtrl,
                decoration: const InputDecoration(labelText: 'Véhicule (optionnel)', prefixIcon: Icon(Icons.local_shipping_outlined)),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Notes (optionnel)', alignLabelWithHint: true),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _soumettre,
                child: Text(_modeEdition ? 'Enregistrer' : 'Créer le créneau'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
