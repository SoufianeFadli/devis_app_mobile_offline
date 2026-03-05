import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../services/pdf_service.dart';
import '../../state/devis_controller.dart';
import '../../widgets/devis_table.dart';
import '../../widgets/money_text.dart';

class DevisPreviewPage extends StatelessWidget {
  const DevisPreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final devisCtrl = context.watch<DevisController>();
    final devis = devisCtrl.current;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Aperçu devis"),
        actions: [
          IconButton(
            onPressed: devis == null
                ? null
                : () async {
                    try {
                      await PdfService().sharePdf(devis);
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Erreur PDF/Partage: $e")),
                        );
                      }
                    }
                  },
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: "Générer & partager PDF",
          ),
        ],
      ),
      body: devis == null
          ? const Center(child: Text("Aucun devis courant. Génère un devis d'abord."))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Réf: ${devis.refDevis}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text("Date: ${devis.dateDevis}"),
                        Text("Client: ${devis.client}"),
                        Text("Chantier: ${devis.chantier}"),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total HT", style: TextStyle(fontWeight: FontWeight.w600)),
                            MoneyText(devis.totalHt),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("TVA 20%", style: TextStyle(fontWeight: FontWeight.w600)),
                            MoneyText(devis.tva),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total TTC", style: TextStyle(fontWeight: FontWeight.w700)),
                            MoneyText(
                              devis.totalTtc,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text("Transport appliqué: ${Fmt.dh(devis.transportTotalChoisi)}"),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DevisTable(lignes: devis.lignes),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}