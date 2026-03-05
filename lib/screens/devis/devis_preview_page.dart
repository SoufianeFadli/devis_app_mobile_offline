import 'dart:ui' show Rect;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../services/pdf_service.dart';
import '../../state/devis_controller.dart';
import '../../widgets/devis_table.dart';
import '../../widgets/money_text.dart';

class DevisPreviewPage extends StatelessWidget {
  const DevisPreviewPage({super.key});

  Rect _rectFromKey(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return const Rect.fromLTWH(1, 1, 10, 10);

    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return const Rect.fromLTWH(1, 1, 10, 10);

    final topLeft = box.localToGlobal(Offset.zero);
    final size = box.size;

    // Rect non-zéro dans l'espace global
    return Rect.fromLTWH(topLeft.dx, topLeft.dy, size.width, size.height);
  }

  @override
  Widget build(BuildContext context) {
    final devisCtrl = context.watch<DevisController>();
    final devis = devisCtrl.current;

    final pdfBtnKey = GlobalKey();
    final shareBtnKey = GlobalKey();

    Future<void> doShare({required GlobalKey fromKey}) async {
      if (devis == null) return;
      try {
        final origin = _rectFromKey(fromKey);
        await PdfService().sharePdf(devis, sharePositionOrigin: origin);
      } catch (e, st) {
        debugPrint("PDF SHARE ERROR: $e");
        debugPrintStack(stackTrace: st);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Erreur partage PDF: $e")),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Aperçu devis"),
        actions: [
          IconButton(
            key: pdfBtnKey,
            onPressed: devis == null ? null : () => doShare(fromKey: pdfBtnKey),
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: "Exporter / Partager PDF",
          ),
          IconButton(
            key: shareBtnKey,
            onPressed: devis == null ? null : () => doShare(fromKey: shareBtnKey),
            icon: const Icon(Icons.share),
            tooltip: "Partager",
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
                        Text("Réf: ${devis.refDevis}", style: const TextStyle(fontWeight: FontWeight.bold)),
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
                            MoneyText(devis.totalTtc, style: const TextStyle(fontWeight: FontWeight.w700)),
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
              ],
            ),
    );
  }
}