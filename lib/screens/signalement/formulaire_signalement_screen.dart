import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/depot_sauvage.dart';
import '../../providers/auth_provider.dart';
import '../../providers/depot_provider.dart';
import '../../services/geolocalisation_service.dart';
import '../../utils/validateurs.dart';

/// Formulaire de signalement d'un dépôt sauvage : description, gravité,
/// géolocalisation obligatoire et photo optionnelle.
class FormulaireSignalementScreen extends StatefulWidget {
  const FormulaireSignalementScreen({super.key});

  @override
  State<FormulaireSignalementScreen> createState() => _FormulaireSignalementScreenState();
}

class _FormulaireSignalementScreenState extends State<FormulaireSignalementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionCtrl = TextEditingController();
  final _adresseCtrl = TextEditingController();
  final _geoService = GeolocalisationService();
  final _picker = ImagePicker();

  GraviteDepot _gravite = GraviteDepot.moyenne;
  double? _latitude;
  double? _longitude;
  String? _photoPath;
  bool _chargementGeo = false;
  bool _envoiEnCours = false;

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    _adresseCtrl.dispose();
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

  Future<void> _prendrePhoto() async {
    try {
      final image = await _picker.pickImage(source: ImageSource.camera, imageQuality: 70);
      if (image != null) setState(() => _photoPath = image.path);
    } catch (_) {
      // Caméra indisponible dans cet environnement (ex: émulateur sans caméra) : ignoré.
    }
  }

  Future<void> _soumettre() async {
    if (!_formKey.currentState!.validate()) return;
    if (_latitude == null || _longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez localiser le dépôt sauvage avant d\'envoyer.')),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final provider = context.read<DepotProvider>();
    setState(() => _envoiEnCours = true);

    final depot = DepotSauvage(
      utilisateurId: auth.utilisateur!.id!,
      description: _descriptionCtrl.text.trim(),
      latitude: _latitude!,
      longitude: _longitude!,
      adresseApproximative: _adresseCtrl.text.trim(),
      gravite: _gravite,
      photoPath: _photoPath,
    );

    final succes = await provider.signaler(depot);
    setState(() => _envoiEnCours = false);

    if (succes && mounted) {
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.erreur ?? 'Erreur lors de l\'envoi du signalement')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Signaler un dépôt sauvage')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _descriptionCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Décrivez le dépôt sauvage',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: Validateurs.description,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _adresseCtrl,
                decoration: const InputDecoration(labelText: 'Adresse approximative (repère)', prefixIcon: Icon(Icons.signpost_outlined)),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<GraviteDepot>(
                initialValue: _gravite,
                decoration: const InputDecoration(labelText: 'Niveau de gravité', prefixIcon: Icon(Icons.priority_high)),
                items: GraviteDepot.values
                    .map((g) => DropdownMenuItem(value: g, child: Text(graviteLabel(g))))
                    .toList(),
                onChanged: (v) => setState(() => _gravite = v ?? GraviteDepot.moyenne),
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
                      : 'Localiser le dépôt (obligatoire)',
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _prendrePhoto,
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(_photoPath == null ? 'Ajouter une photo (optionnel)' : 'Photo ajoutée ✓'),
              ),
              if (_photoPath != null) ...[
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(_photoPath!), height: 160, fit: BoxFit.cover),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _envoiEnCours ? null : _soumettre,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800),
                child: _envoiEnCours
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Envoyer le signalement'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
