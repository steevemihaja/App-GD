import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../collecte/liste_collectes_screen.dart';
import '../signalement/liste_signalements_screen.dart';
import '../planning/planning_screen.dart';
import '../profil/profil_screen.dart';
import 'accueil_screen.dart';

/// Écran principal après connexion : navigation par onglets (bottom nav).
/// Les onglets visibles dépendent du rôle de l'utilisateur connecté.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _indexActuel = 0;

  @override
  Widget build(BuildContext context) {
    final ecrans = [
      const AccueilScreen(),
      const ListeCollectesScreen(),
      const ListeSignalementsScreen(),
      const PlanningScreen(),
      const ProfilScreen(),
    ];

    final items = [
      const BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Accueil'),
      const BottomNavigationBarItem(icon: Icon(Icons.local_shipping_outlined), activeIcon: Icon(Icons.local_shipping), label: 'Collectes'),
      const BottomNavigationBarItem(icon: Icon(Icons.report_problem_outlined), activeIcon: Icon(Icons.report_problem), label: 'Signalements'),
      const BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), activeIcon: Icon(Icons.calendar_month), label: 'Planning'),
      const BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profil'),
    ];

    return Scaffold(
      body: IndexedStack(index: _indexActuel, children: ecrans),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _indexActuel,
        onTap: (i) => setState(() => _indexActuel = i),
        items: items,
        selectedFontSize: 11,
        unselectedFontSize: 11,
      ),
    );
  }
}
