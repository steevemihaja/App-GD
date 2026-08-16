import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/demande_collecte.dart';
import '../../providers/auth_provider.dart';
import '../../providers/collecte_provider.dart';
import '../../services/geolocalisation_service.dart';
import '../../utils/validateurs.dart';

/// Formulaire de création (et modification) d'une demande de collecte.
/// Permet de récupérer automatiquement la position GPS de l'utilisateur.
class FormulaireCollecteScreen extends StatefulWidget {
  final DemandeCollecte? demandeExistante;
  const FormulaireCollecteScreen({super.key, this.demandeExistante});

  @override
  State<FormulaireCollecteScreen> createState() => _FormulaireCollecteScreenState();
}

class _FormulaireCollecteScreenState extends State<FormulaireCollecteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _adresseCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _geoService = GeolocalisationService();

  TypeDechet _typeDechet = TypeDechet.menager;
  DateTime _dateSouhaitee = DateTime.now().add(const Duration(days: 1));
  double? _latitude;
  double? _longitude;
  bool _chargementGeo = false;
  bool _envoiEnCours = false;

  bool get _modeEdition => widget.demandeExistante != null;

  @override
  void initState() {
    super.initState();
    if (_modeEdition) {
      final d = widget.demandeExistante!;
      _adresseCtrl.text = d.adresse;
      _descriptionCtrl.text = d.description;
      _typeDechet = d.typeDechet;
      _dateSouhaitee = d.dateSouhaitee;
      _latitude = d.latitude;
      _longitude = d.longitude;
    }
  }

  @override
  void dispose() {
    _adresseCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _localiser() async {
    setState(() => _chargementGeo = true);
    try {
      final position = await _geoService.obtenirPositionActuelle();
      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Position GPS récupérée avec succès.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _chargementGeo = false);
    }
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateSouhaitee,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (date != null) setState(() => _dateSouhaitee = date);
  }

  Future<void> _soumettre() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final provider = context.read<CollecteProvider>();
    setState(() => _envoiEnCours = true);

    final demande = DemandeCollecte(
      id: widget.demandeExistante?.id,
      utilisateurId: auth.utilisateur!.id!,
      typeDechet: _typeDechet,
      adresse: _adresseCtrl.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      dateSouhaitee: _dateSouhaitee,
      description: _descriptionCtrl.text.trim(),
      statut: widget.demandeExistante?.statut ?? StatutCollecte.enAttente,
    );

    final succes = _modeEdition
        ? await provider.modifierDemande(demande)
        : await provider.creerDemande(demande);

    setState(() => _envoiEnCours = false);

    if (succes && mounted) {
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.erreur ?? 'Une erreur est survenue')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeEdition ? 'Modifier la demande' : 'Nouvelle demande de collecte')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<TypeDechet>(
                initialValue: _typeDechet,
                decoration: const InputDecoration(labelText: 'Type de déchet', prefixIcon: Icon(Icons.category_outlined)),
                items: TypeDechet.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(typeDechetLabel(t))))
                    .toList(),
                onChanged: (v) => setState(() => _typeDechet = v ?? TypeDechet.menager),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _adresseCtrl,
                decoration: const InputDecoration(labelText: 'Adresse de collecte', prefixIcon: Icon(Icons.location_on_outlined)),
                validator: Validateurs.adresse,
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _chargementGeo ? null : _localiser,
                icon: _chargementGeo
                    ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location),
                label: Text(
                  _latitude != null
                      ? 'Position: ${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)}'
                      : 'Utiliser ma position actuelle (GPS)',
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _choisirDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Date souhaitée', prefixIcon: Icon(Icons.calendar_today_outlined)),
                  child: Text(DateFormat('dd/MM/yyyy').format(_dateSouhaitee)),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (quantité, précisions...)',
                  alignLabelWithHint: true,
                ),
                validator: (v) => Validateurs.description(v, min: 5),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _envoiEnCours ? null : _soumettre,
                child: _envoiEnCours
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Text(_modeEdition ? 'Enregistrer les modifications' : 'Envoyer la demande'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
