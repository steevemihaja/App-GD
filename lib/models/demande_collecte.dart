enum StatutCollecte { enAttente, planifiee, enCours, terminee, annulee }

StatutCollecte statutFromString(String value) {
  return StatutCollecte.values.firstWhere(
    (s) => s.name == value,
    orElse: () => StatutCollecte.enAttente,
  );
}

String statutLabel(StatutCollecte s) {
  switch (s) {
    case StatutCollecte.enAttente:
      return 'En attente';
    case StatutCollecte.planifiee:
      return 'Planifiée';
    case StatutCollecte.enCours:
      return 'En cours';
    case StatutCollecte.terminee:
      return 'Terminée';
    case StatutCollecte.annulee:
      return 'Annulée';
  }
}

enum TypeDechet { menager, plastique, verre, organique, electronique, encombrant, autre }

String typeDechetLabel(TypeDechet t) {
  switch (t) {
    case TypeDechet.menager:
      return 'Ménager';
    case TypeDechet.plastique:
      return 'Plastique';
    case TypeDechet.verre:
      return 'Verre';
    case TypeDechet.organique:
      return 'Organique';
    case TypeDechet.electronique:
      return 'Électronique';
    case TypeDechet.encombrant:
      return 'Encombrant';
    case TypeDechet.autre:
      return 'Autre';
  }
}

TypeDechet typeDechetFromString(String value) {
  return TypeDechet.values.firstWhere(
    (t) => t.name == value,
    orElse: () => TypeDechet.autre,
  );
}

/// Représente une demande de collecte de déchets faite par un citoyen.
class DemandeCollecte {
  final int? id;
  final int utilisateurId;
  final TypeDechet typeDechet;
  final String adresse;
  final double? latitude;
  final double? longitude;
  final DateTime dateSouhaitee;
  final String description;
  final StatutCollecte statut;
  final DateTime dateCreation;
  final int? agentId; // agent assigné (nullable)

  DemandeCollecte({
    this.id,
    required this.utilisateurId,
    required this.typeDechet,
    required this.adresse,
    this.latitude,
    this.longitude,
    required this.dateSouhaitee,
    this.description = '',
    this.statut = StatutCollecte.enAttente,
    DateTime? dateCreation,
    this.agentId,
  }) : dateCreation = dateCreation ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'utilisateurId': utilisateurId,
      'typeDechet': typeDechet.name,
      'adresse': adresse,
      'latitude': latitude,
      'longitude': longitude,
      'dateSouhaitee': dateSouhaitee.toIso8601String(),
      'description': description,
      'statut': statut.name,
      'dateCreation': dateCreation.toIso8601String(),
      'agentId': agentId,
    };
  }

  factory DemandeCollecte.fromMap(Map<String, dynamic> map) {
    return DemandeCollecte(
      id: map['id'] as int?,
      utilisateurId: map['utilisateurId'] as int,
      typeDechet: typeDechetFromString(map['typeDechet'] as String),
      adresse: map['adresse'] as String,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      dateSouhaitee: DateTime.parse(map['dateSouhaitee'] as String),
      description: map['description'] as String? ?? '',
      statut: statutFromString(map['statut'] as String),
      dateCreation: DateTime.parse(map['dateCreation'] as String),
      agentId: map['agentId'] as int?,
    );
  }

  DemandeCollecte copyWith({
    TypeDechet? typeDechet,
    String? adresse,
    double? latitude,
    double? longitude,
    DateTime? dateSouhaitee,
    String? description,
    StatutCollecte? statut,
    int? agentId,
  }) {
    return DemandeCollecte(
      id: id,
      utilisateurId: utilisateurId,
      typeDechet: typeDechet ?? this.typeDechet,
      adresse: adresse ?? this.adresse,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      dateSouhaitee: dateSouhaitee ?? this.dateSouhaitee,
      description: description ?? this.description,
      statut: statut ?? this.statut,
      dateCreation: dateCreation,
      agentId: agentId ?? this.agentId,
    );
  }
}
