import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/devis_result.dart';

class PdfService {
  // --- Fonts (Unicode safe) ---
  Future<pw.Font> _fontRegular() async {
    final data = await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
    return pw.Font.ttf(data);
  }

  Future<pw.Font> _fontBold() async {
    final data = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
    return pw.Font.ttf(data);
  }

  Future<Uint8List> buildPdfBytes(DevisResult devis) async {
    // Logo
    final logoData =
        (await rootBundle.load('assets/logo_sbbm.jpg')).buffer.asUint8List();
    final logo = pw.MemoryImage(logoData);

    // Fonts
    final fontR = await _fontRegular();
    final fontB = await _fontBold();

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(
        base: fontR,
        bold: fontB,
      ),
    );

    // Helpers format
    String dh(num v) => "${v.toStringAsFixed(2)} DH";
    String n3(num v) => v.toStringAsFixed(3);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (ctx) => [
          // ===== ENTÊTE =====
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: 90,
                height: 55,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                padding: const pw.EdgeInsets.all(6),
                child: pw.Image(logo, fit: pw.BoxFit.contain),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'SOCIÉTÉ DE BÂTIMENTS ET BÉTON MOULÉ "SBBM"',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Lot 410 Sidi Ghanem Q.I Marrakech\n'
                      'Tél : +212 5 24 33 54 48  -  Email : sbbmdga@gmail.com',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'RC : 7683  -  IF : 06501586  -  ICE : 001541978000061',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                  ],
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 14),

          // ===== BANDEAU DEVIS =====
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey200,
              borderRadius: pw.BorderRadius.circular(8),
              border: pw.Border.all(color: PdfColors.grey300),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'DEVIS N° ${devis.refDevis}',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Pour : ${devis.client}  -  Chantier : ${devis.chantier}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  'Date : ${devis.dateDevis}  -  Validité : ${devis.validite}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 12),

          // ===== CARTES INFOS =====
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: _infoCard(
                  title: "INFORMATIONS CLIENT",
                  rows: {
                    "Code client": devis.codeClient,
                    "Client": devis.client,
                    "Adresse chantier": devis.chantier,
                  },
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                child: _infoCard(
                  title: "PARAMÈTRES DU DEVIS",
                  rows: {
                    "Réf devis": devis.refDevis,
                    "Distance (km)": devis.input.distanceKm.toStringAsFixed(2),
                    "Mode transport": devis.input.modeTransport == "rendu"
                        ? "Rendu chantier"
                        : "Départ usine",
                  },
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 10),

          _infoCard(
            title: "RÉCAPITULATIF",
            rows: {
              "Transport total appliqué": dh(devis.transportTotalChoisi),
            },
            emphasizeLast: true,
          ),

          pw.SizedBox(height: 12),

          // ===== TABLE =====
          pw.Text(
            "DÉTAIL DES FOURNITURES",
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),

          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            columnWidths: {
              0: const pw.FlexColumnWidth(2.4),
              1: const pw.FlexColumnWidth(1.2),
              2: const pw.FlexColumnWidth(0.9),
              3: const pw.FlexColumnWidth(0.9),
              4: const pw.FlexColumnWidth(1.2),
              5: const pw.FlexColumnWidth(1.2),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _th("Désignation"),
                  _th("Longueur / Surface"),
                  _th("Étriers"),
                  _th("Quantité"),
                  _th("Prix unitaire HT"),
                  _th("Total ligne HT"),
                ],
              ),
              ...devis.lignes.map((l) {
                final longueur =
                    l.longueur == null ? "" : l.longueur!.toStringAsFixed(2);
                final etrier = l.etrier == null ? "" : l.etrier.toString();
                return pw.TableRow(
                  children: [
                    _td(l.type),
                    _tdRight(longueur),
                    _tdRight(etrier),
                    _tdRight(l.nombre.toString()),
                    _tdRight(n3(l.prix)),
                    _tdRight(l.total.toStringAsFixed(2), bold: true),
                  ],
                );
              }),
            ],
          ),

          pw.SizedBox(height: 10),

          // ===== TOTAUX =====
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 240,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                children: [
                  _totRow("TOTAL H.T.", dh(devis.totalHt)),
                  _totRow("T.V.A 20%", dh(devis.tva)),
                  pw.Divider(color: PdfColors.grey300),
                  _totRow("TOTAL T.T.C", dh(devis.totalTtc), strong: true),
                ],
              ),
            ),
          ),

          pw.SizedBox(height: 14),

          // ===== CONDITIONS & SIGNATURE =====
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 3,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "CONDITIONS DU DEVIS",
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                      ),
                      pw.SizedBox(height: 6),
                      _dash("Devis établi sur la base des plans BA ou informations techniques fournis par le client."),
                      _dash("Toute modification ultérieure pourra donner lieu à un devis complémentaire."),
                      _dash("Les prix indiqués sont exprimés en Dirhams H.T., TVA en sus."),
                      _dash("Validité de l’offre : ${devis.validite} à compter de la date du devis."),
                      _dash("Le transport est calculé selon la distance usine - chantier et les charges maximales autorisées."),
                    ],
                  ),
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Expanded(
                flex: 2,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Pour la Société de Bâtiments et Béton Moulé "SBBM"',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                      pw.Text("Visa et cachet de la société",
                          style: const pw.TextStyle(fontSize: 9)),
                      pw.SizedBox(height: 50),
                      pw.Text("Commercial : ____________________",
                          style: const pw.TextStyle(fontSize: 9)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return doc.save();
  }

  /// ✅ IMPORTANT iOS:
  /// sharePositionOrigin doit être non-null et non-zero sur iPad (popover).
  Future<void> sharePdf(
    DevisResult devis, {
    Rect? sharePositionOrigin,
  }) async {
    final bytes = await buildPdfBytes(devis);
    final fileName = "Devis_${devis.refDevis}.pdf";

    final xfile = XFile.fromData(
      bytes,
      name: fileName,
      mimeType: "application/pdf",
    );

    final origin = (sharePositionOrigin == null ||
            sharePositionOrigin.width <= 0 ||
            sharePositionOrigin.height <= 0)
        ? const Rect.fromLTWH(1, 1, 10, 10) // ✅ fallback non-zéro
        : sharePositionOrigin;

    await Share.shareXFiles(
      [xfile],
      subject: "Devis ${devis.refDevis}",
      text: "Veuillez trouver ci-joint le devis ${devis.refDevis}.",
      sharePositionOrigin: origin,
    );
  }

  // ===== Widgets helpers =====

  pw.Widget _dash(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 3),
        child: pw.Text(
          "- $text",
          style: const pw.TextStyle(fontSize: 9),
        ),
      );

  pw.Widget _infoCard({
    required String title,
    required Map<String, String> rows,
    bool emphasizeLast = false,
  }) {
    final entries = rows.entries.toList();
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          ),
          pw.SizedBox(height: 8),
          ...List.generate(entries.length, (i) {
            final e = entries[i];
            final isLast = i == entries.length - 1;
            final strong = emphasizeLast && isLast;
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 4),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(
                    child: pw.Text(
                      e.key,
                      style: const pw.TextStyle(
                        fontSize: 9,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 10),
                  pw.Text(
                    e.value,
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight:
                          strong ? pw.FontWeight.bold : pw.FontWeight.normal,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  pw.Widget _th(String s) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Text(
          s,
          style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
        ),
      );

  pw.Widget _td(String s) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Text(s, style: const pw.TextStyle(fontSize: 9)),
      );

  pw.Widget _tdRight(String s, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.all(6),
        child: pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            s,
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ),
      );

  pw.Widget _totRow(String label, String value, {bool strong = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: strong ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: strong ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}