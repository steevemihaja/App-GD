import 'package:flutter/material.dart';

/// Affiche un indicateur de chargement, un message d'erreur avec bouton
/// de réessai, ou un état vide — pour uniformiser la gestion des états
/// asynchrones dans toute l'application.
class EtatChargementWidget extends StatelessWidget {
  const EtatChargementWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class EtatErreurWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onReessayer;

  const EtatErreurWidget({super.key, required this.message, this.onReessayer});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onReessayer != null) ...[
              const SizedBox(height: 12),
              ElevatedButton(onPressed: onReessayer, child: const Text('Réessayer')),
            ],
          ],
        ),
      ),
    );
  }
}

class EtatVideWidget extends StatelessWidget {
  final String message;
  final IconData icone;

  const EtatVideWidget({super.key, required this.message, this.icone = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, color: Colors.grey.shade400, size: 56),
            const SizedBox(height: 12),
            Text(message, style: TextStyle(color: Colors.grey.shade600), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
