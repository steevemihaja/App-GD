enum GraviteDepot { faible, moyenne, elevee }

String graviteLabel(GraviteDepot g) {
  switch (g) {
    case GraviteDepot.faible:
      return 'Faible';
    case GraviteDepot.moyenne:
      return 'Moyenne';
    case GraviteDepot.elevee:
      return 'Élevée';
  }
}

GraviteDepot graviteFromString(String value) {
  return GraviteDepot.values.firstWhere(
    (g) => g.name == value,
    orElse: () => GraviteDepot.moyenne,
  );
}

enum StatutSignalement { signale, verifie, traite, rejete }

String statutSignalementLabel(StatutSignalement s) {
  switch (s) {
    case StatutSignalement.signale:
      return 'Signalé';
    case StatutSignalement.verifie:
      return 'Vérifié';
    case StatutSignalement.traite:
      return 'Traité';
    case StatutSignalement.rejete:
      return 'Rejeté';
  }
}

StatutSignalement statutSignalementFromString(String value) {
  return StatutSignalement.values.firstWhere(
    (s) => s.name == value,
    orElse: () => StatutSignalement.signale,
  );
}

/// Signalement d'un dépôt sauvage de déchets par un citoyen, géolocalisé.
class DepotSauvage {
  final int? id;
  final int utilisateurId;
  final String description;
  final double latitude;
  final double longitude;
  final String adresseApproximative;
  final GraviteDepot gravite;
  final StatutSignalement statut;
  final String? photoPath;
  final DateTime dateSignalement;

  DepotSauvage({
    this.id,
    required this.utilisateurId,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.adresseApproximative = '',
    this.gravite = GraviteDepot.moyenne,
    this.statut = StatutSignalement.signale,
    this.photoPath,
    DateTime? dateSignalement,
  }) : dateSignalement = dateSignalement ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'utilisateurId': utilisateurId,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'adresseApproximative': adresseApproximative,
      'gravite': gravite.name,
      'statut': statut.name,
      'photoPath': photoPath,
      'dateSignalement': dateSignalement.toIso8601String(),
    };
  }

  factory DepotSauvage.fromMap(Map<String, dynamic> map) {
    return DepotSauvage(
      id: map['id'] as int?,
      utilisateurId: map['utilisateurId'] as int,
      description: map['description'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      adresseApproximative: map['adresseApproximative'] as String? ?? '',
      gravite: graviteFromString(map['gravite'] as String),
      statut: statutSignalementFromString(map['statut'] as String),
      photoPath: map['photoPath'] as String?,
      dateSignalement: DateTime.parse(map['dateSignalement'] as String),
    );
  }

  DepotSauvage copyWith({
    String? description,
    double? latitude,
    double? longitude,
    String? adresseApproximative,
    GraviteDepot? gravite,
    StatutSignalement? statut,
    String? photoPath,
  }) {
    return DepotSauvage(
      id: id,
      utilisateurId: utilisateurId,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      adresseApproximative: adresseApproximative ?? this.adresseApproximative,
      gravite: gravite ?? this.gravite,
      statut: statut ?? this.statut,
      photoPath: photoPath ?? this.photoPath,
      dateSignalement: dateSignalement,
    );
  }
}
