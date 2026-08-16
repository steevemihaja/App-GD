/// Rôles disponibles dans l'application.
/// - citoyen : peut demander des collectes et signaler des dépôts sauvages
/// - agent   : gère le planning et met à jour le suivi des collectes
/// - admin   : accès complet + tableau de bord global
enum RoleUtilisateur { citoyen, agent, admin }

RoleUtilisateur roleFromString(String value) {
  return RoleUtilisateur.values.firstWhere(
    (r) => r.name == value,
    orElse: () => RoleUtilisateur.citoyen,
  );
}

class Utilisateur {
  final int? id;
  final String nom;
  final String email;
  final String motDePasseHash;
  final String telephone;
  final RoleUtilisateur role;
  final DateTime dateCreation;

  Utilisateur({
    this.id,
    required this.nom,
    required this.email,
    required this.motDePasseHash,
    required this.telephone,
    this.role = RoleUtilisateur.citoyen,
    DateTime? dateCreation,
  }) : dateCreation = dateCreation ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'email': email,
      'motDePasseHash': motDePasseHash,
      'telephone': telephone,
      'role': role.name,
      'dateCreation': dateCreation.toIso8601String(),
    };
  }

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      email: map['email'] as String,
      motDePasseHash: map['motDePasseHash'] as String,
      telephone: map['telephone'] as String,
      role: roleFromString(map['role'] as String),
      dateCreation: DateTime.parse(map['dateCreation'] as String),
    );
  }

  Utilisateur copyWith({
    int? id,
    String? nom,
    String? email,
    String? motDePasseHash,
    String? telephone,
    RoleUtilisateur? role,
  }) {
    return Utilisateur(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      motDePasseHash: motDePasseHash ?? this.motDePasseHash,
      telephone: telephone ?? this.telephone,
      role: role ?? this.role,
      dateCreation: dateCreation,
    );
  }
}
