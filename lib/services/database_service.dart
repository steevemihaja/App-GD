import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Service central d'accès à la base SQLite locale.
/// Toutes les tables de l'application sont créées ici.
/// (Si le projet est connecté à un backend, ce service peut être
/// remplacé/complété par un ApiService qui parle à l'API REST.)
class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (kIsWeb || !Platform.isAndroid && !Platform.isIOS) {
      // Initialize FFI for web/desktop platforms
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final path = 'ecodechets.db';
      return openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );
    } else {
      // Mobile platforms use standard sqflite
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'ecodechets.db');
      return openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        motDePasseHash TEXT NOT NULL,
        telephone TEXT NOT NULL,
        role TEXT NOT NULL,
        dateCreation TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE demandes_collecte (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        utilisateurId INTEGER NOT NULL,
        typeDechet TEXT NOT NULL,
        adresse TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        dateSouhaitee TEXT NOT NULL,
        description TEXT,
        statut TEXT NOT NULL,
        dateCreation TEXT NOT NULL,
        agentId INTEGER,
        FOREIGN KEY (utilisateurId) REFERENCES utilisateurs (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE depots_sauvages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        utilisateurId INTEGER NOT NULL,
        description TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        adresseApproximative TEXT,
        gravite TEXT NOT NULL,
        statut TEXT NOT NULL,
        photoPath TEXT,
        dateSignalement TEXT NOT NULL,
        FOREIGN KEY (utilisateurId) REFERENCES utilisateurs (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE plannings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        zone TEXT NOT NULL,
        dateHeure TEXT NOT NULL,
        agentId INTEGER NOT NULL,
        vehicule TEXT,
        demandeIds TEXT,
        notes TEXT
      )
    ''');

    // Compte administrateur par défaut (mot de passe: admin123)
    await db.insert('utilisateurs', {
      'nom': 'Administrateur',
      'email': 'admin@ecodechets.mg',
      'motDePasseHash': _sha256Like('admin123'),
      'telephone': '0340000000',
      'role': 'admin',
      'dateCreation': DateTime.now().toIso8601String(),
    });
  }

  // Hash simplifié (voir AuthService pour le hash réellement utilisé).
  String _sha256Like(String input) => input;

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
