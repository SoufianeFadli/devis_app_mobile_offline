import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../state/devis_controller.dart';
import '../../state/settings_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return Scaffold(
      appBar: AppBar(title: const Text("Devis Mobile Offline")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, Routes.devisForm),
              icon: const Icon(Icons.add),
              label: const Text("Nouveau devis"),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                await context.read<DevisController>().loadHistory();
                if (!context.mounted) return;
                Navigator.pushNamed(context, Routes.devisPreview);
              },
              icon: const Icon(Icons.history),
              label: const Text("Historique / Aperçu"),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                if (settings.pinEnabled) {
                  Navigator.pushNamed(context, Routes.pinGate);
                } else {
                  Navigator.pushNamed(context, Routes.settings);
                }
              },
              icon: const Icon(Icons.settings),
              label: const Text("Paramètres"),
            ),
          ],
        ),
      ),
    );
  }
}