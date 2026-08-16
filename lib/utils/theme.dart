import 'package:flutter/material.dart';

/// Palette et thème centralisés de l'application EcoDéchets.
class AppCouleurs {
  static const vertPrincipal = Color(0xFF2E7D32);
  static const vertClair = Color(0xFF81C784);
  static const orangeAlerte = Color(0xFFEF6C00);
  static const rougeErreur = Color(0xFFC62828);
  static const fondClair = Color(0xFFF4F6F5);
  static const grisTexte = Color(0xFF616161);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: AppCouleurs.vertPrincipal,
      scaffoldBackgroundColor: AppCouleurs.fondClair,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppCouleurs.vertPrincipal,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppCouleurs.vertPrincipal,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      ),
    );
  }
}
