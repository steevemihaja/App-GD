import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'providers/auth_provider.dart';
import 'providers/collecte_provider.dart';
import 'providers/depot_provider.dart';
import 'providers/planning_provider.dart';
import 'services/notification_service.dart';
import 'utils/theme.dart';
import 'screens/auth/connexion_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sur desktop (Linux/Windows/macOS), sqflite a besoin du moteur FFI.
  // Sur Android/iOS, le moteur natif de sqflite est utilisé directement.
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await initializeDateFormatting('fr_FR', null);
  await NotificationService.instance.initialiser();
  runApp(const EcoDechetsApp());
}

/// Application EcoDéchets : collecte et gestion des déchets.
/// Architecture : lib/models, lib/services, lib/providers, lib/screens, lib/widgets.
/// Gestion d'état : Provider. Persistance locale : SQLite (sqflite).
class EcoDechetsApp extends StatelessWidget {
  const EcoDechetsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..verifierSession()),
        ChangeNotifierProvider(create: (_) => CollecteProvider()),
        ChangeNotifierProvider(create: (_) => DepotProvider()),
        ChangeNotifierProvider(create: (_) => PlanningProvider()),
      ],
      child: MaterialApp(
        title: 'EcoDéchets',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        home: const _RacineApp(),
      ),
    );
  }
}

/// Redirige vers l'écran de connexion ou le tableau de bord
/// selon l'état de la session utilisateur.
class _RacineApp extends StatelessWidget {
  const _RacineApp();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    switch (auth.etat) {
      case EtatAuth.initial:
      case EtatAuth.chargement:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case EtatAuth.connecte:
        return const DashboardScreen();
      case EtatAuth.deconnecte:
      case EtatAuth.erreur:
        return const ConnexionScreen();
    }
  }
}
