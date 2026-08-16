/// Fonctions de validation réutilisables pour les formulaires de l'application.
class Validateurs {
  static String? champObligatoire(String? valeur, {String champ = 'Ce champ'}) {
    if (valeur == null || valeur.trim().isEmpty) {
      return '$champ est obligatoire';
    }
    return null;
  }

  static String? email(String? valeur) {
    if (valeur == null || valeur.trim().isEmpty) return 'L\'email est obligatoire';
    final regex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!regex.hasMatch(valeur.trim())) return 'Email invalide';
    return null;
  }

  static String? motDePasse(String? valeur) {
    if (valeur == null || valeur.isEmpty) return 'Le mot de passe est obligatoire';
    if (valeur.length < 6) return 'Minimum 6 caractères';
    return null;
  }

  static String? confirmationMotDePasse(String? valeur, String motDePasse) {
    if (valeur != motDePasse) return 'Les mots de passe ne correspondent pas';
    return null;
  }

  static String? telephone(String? valeur) {
    if (valeur == null || valeur.trim().isEmpty) return 'Le téléphone est obligatoire';
    final regex = RegExp(r'^[0-9+\s]{7,15}$');
    if (!regex.hasMatch(valeur.trim())) return 'Numéro de téléphone invalide';
    return null;
  }

  static String? adresse(String? valeur) {
    if (valeur == null || valeur.trim().length < 5) {
      return 'Adresse trop courte (min. 5 caractères)';
    }
    return null;
  }

  static String? description(String? valeur, {int min = 10}) {
    if (valeur == null || valeur.trim().length < min) {
      return 'Description trop courte (min. $min caractères)';
    }
    return null;
  }
}
