/// Représente un créneau planifié pour une tournée de collecte,
/// assigné à un agent, sur une zone/quartier donné.
class PlanningCollecte {
  final int? id;
  final String zone;
  final DateTime dateHeure;
  final int agentId;
  final String vehicule;
  final List<int> demandeIds; // demandes de collecte rattachées à ce créneau
  final String notes;

  PlanningCollecte({
    this.id,
    required this.zone,
    required this.dateHeure,
    required this.agentId,
    this.vehicule = '',
    this.demandeIds = const [],
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'zone': zone,
      'dateHeure': dateHeure.toIso8601String(),
      'agentId': agentId,
      'vehicule': vehicule,
      'demandeIds': demandeIds.join(','),
      'notes': notes,
    };
  }

  factory PlanningCollecte.fromMap(Map<String, dynamic> map) {
    final idsStr = (map['demandeIds'] as String? ?? '');
    return PlanningCollecte(
      id: map['id'] as int?,
      zone: map['zone'] as String,
      dateHeure: DateTime.parse(map['dateHeure'] as String),
      agentId: map['agentId'] as int,
      vehicule: map['vehicule'] as String? ?? '',
      demandeIds: idsStr.isEmpty
          ? []
          : idsStr.split(',').map((e) => int.parse(e)).toList(),
      notes: map['notes'] as String? ?? '',
    );
  }

  PlanningCollecte copyWith({
    String? zone,
    DateTime? dateHeure,
    int? agentId,
    String? vehicule,
    List<int>? demandeIds,
    String? notes,
  }) {
    return PlanningCollecte(
      id: id,
      zone: zone ?? this.zone,
      dateHeure: dateHeure ?? this.dateHeure,
      agentId: agentId ?? this.agentId,
      vehicule: vehicule ?? this.vehicule,
      demandeIds: demandeIds ?? this.demandeIds,
      notes: notes ?? this.notes,
    );
  }
}
