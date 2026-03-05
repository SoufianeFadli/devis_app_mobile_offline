import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/validators.dart';
import '../../models/devis_input.dart';
import '../../services/engine_service.dart';
import '../../state/devis_controller.dart';
import '../../state/settings_controller.dart';
import '../../widgets/labeled_field.dart';
import '../../widgets/loading_button.dart';
import '../../widgets/section_card.dart';

enum SaisieMode { manuel, csv }

const List<String> kPoutrelleTypes = ["113", "114", "115", "135", "157"];
const List<String> kHourdisTypes = ["H8", "H12", "H16", "H20", "H25", "H30"];

class DevisFormPage extends StatefulWidget {
  const DevisFormPage({super.key});

  @override
  State<DevisFormPage> createState() => _DevisFormPageState();
}

class _DevisFormPageState extends State<DevisFormPage> {
  SaisieMode mode = SaisieMode.manuel;
  bool loading = false;
  String? error;

  final codeClientCtrl = TextEditingController();
  final clientCtrl = TextEditingController();
  final chantierCtrl = TextEditingController();
  final distanceCtrl = TextEditingController(text: "0");

  String modeTransport = "depart";
  String transportMode = "auto";
  final transportPoutCtrl = TextEditingController(text: "0");
  final transportHourdisCtrl = TextEditingController(text: "0");

  final remisePoutCtrl = TextEditingController(text: "30");
  final remiseHourdisCtrl = TextEditingController(text: "25");
  final prixCtCtrl = TextEditingController(text: "3");
  final prixTreillisCtrl = TextEditingController(text: "160");

  final surfaceCtCtrl = TextEditingController(text: "0");
  final surfaceTsCtrl = TextEditingController(text: "0");

  final List<Map<String, dynamic>> poutrelles = [
    {"type": "", "longueur": 0.0, "etrier": 0.0, "nombre": 0.0}
  ];
  final List<Map<String, dynamic>> hourdis = [
    {"type": "", "nombre": 0.0}
  ];

  String? csvPath;

  double d(TextEditingController c) => V.parseDouble(c.text);

  @override
  void dispose() {
    codeClientCtrl.dispose();
    clientCtrl.dispose();
    chantierCtrl.dispose();
    distanceCtrl.dispose();
    transportPoutCtrl.dispose();
    transportHourdisCtrl.dispose();
    remisePoutCtrl.dispose();
    remiseHourdisCtrl.dispose();
    prixCtCtrl.dispose();
    prixTreillisCtrl.dispose();
    surfaceCtCtrl.dispose();
    surfaceTsCtrl.dispose();
    super.dispose();
  }

  Future<void> pickCsv() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["csv"],
    );
    if (res == null || res.files.isEmpty) return;
    setState(() => csvPath = res.files.single.path);
  }

  Future<String> _readCsvText(String path) async {
    final bytes = await File(path).readAsBytes();

    // 1) UTF-8 strict
    try {
      final txt = utf8.decode(bytes);
      if (txt.trim().isNotEmpty) return txt;
    } catch (_) {}

    // 2) UTF-8 permissif
    try {
      final txt = utf8.decode(bytes, allowMalformed: true);
      if (txt.trim().isNotEmpty) return txt;
    } catch (_) {}

    // 3) Latin1 (Excel Windows)
    return latin1.decode(bytes, allowInvalid: true);
  }

  bool _rowStartsWith(List<dynamic> r, String v) {
    if (r.isEmpty) return false;
    return (r[0] ?? "").toString().trim().toUpperCase() == v.toUpperCase();
  }

  bool _rowContainsAt(List<dynamic> r, int idx, String v) {
    if (r.length <= idx) return false;
    return (r[idx] ?? "").toString().trim().toUpperCase() ==
        v.toUpperCase();
  }

  bool _isEmptyRow(List<dynamic> r) {
    for (final c in r) {
      if ((c ?? "").toString().trim().isNotEmpty) return false;
    }
    return true;
  }

  Future<void> loadCsvToLines() async {
    if (csvPath == null) throw Exception("Sélectionne un fichier CSV");

    final csvText = await _readCsvText(csvPath!);
    if (csvText.trim().isEmpty) throw Exception("CSV vide");

    // On force ';' car ton fichier est clairement en ';'
    List<List<dynamic>> rows;
    try {
      rows = const CsvToListConverter(fieldDelimiter: ';', eol: '\n').convert(csvText);
    } catch (_) {
      // fallback
      rows = const CsvToListConverter(fieldDelimiter: ';').convert(csvText);
    }

    poutrelles.clear();
    hourdis.clear();

    bool inPoutrelles = false;
    bool inHourdis = false;

    for (final r in rows) {
      if (r.isEmpty) continue;

      // Détection des en-têtes de section
      // POUTRELLES: "REPERE;SOUS TYPE;LONGUEUR/PAS ETRIERS;...;NOMBRE;LONGUEUR;..."
      final isPoutHeader =
          _rowStartsWith(r, "REPERE") &&
          _rowContainsAt(r, 1, "SOUS TYPE") &&
          _rowContainsAt(r, 4, "NOMBRE");

      // HOURDIS: "FAMILLE;DESIGNATION;...;NOMBRE;..."
      final isHourdisHeader =
          _rowStartsWith(r, "FAMILLE") &&
          _rowContainsAt(r, 1, "DESIGNATION") &&
          _rowContainsAt(r, 6, "NOMBRE");

      if (isPoutHeader) {
        inPoutrelles = true;
        inHourdis = false;
        continue; // on saute la ligne d'en-tête
      }

      if (isHourdisHeader) {
        inHourdis = true;
        inPoutrelles = false;
        continue; // on saute la ligne d'en-tête
      }

      // Fin de section si ligne vide
      if (_isEmptyRow(r)) {
        inPoutrelles = false;
        inHourdis = false;
        continue;
      }

      // Stopper si on tombe sur un autre tableau (ex: "CODE;NATURE;...")
      if (_rowStartsWith(r, "CODE") && !inPoutrelles && !inHourdis) {
        continue;
      }

      if (inPoutrelles) {
        // Format attendu:
        // 0 REPERE, 1 SOUS TYPE (113/135/...), 2 LONGUEUR/PAS ETRIERS, 4 NOMBRE, 5 LONGUEUR
        final sousTypeRaw = r.length > 1 ? r[1].toString() : "";
        final type = sousTypeRaw.trim().replaceAll(RegExp(r"\.0$"), "");
        final etrier = V.parseDouble(r.length > 2 ? r[2].toString() : "0");
        final nombre = V.parseDouble(r.length > 4 ? r[4].toString() : "0");
        final longueur = V.parseDouble(r.length > 5 ? r[5].toString() : "0");

        // On ne garde que les lignes utiles
        if (type.isEmpty || longueur <= 0 || nombre <= 0) continue;

        poutrelles.add({
          "type": type,
          "longueur": longueur,
          "etrier": etrier,
          "nombre": nombre,
        });
        continue;
      }

      if (inHourdis) {
        // Format attendu:
        // 0 FAMILLE, 1 DESIGNATION (H16/H20/...), 6 NOMBRE
        final designationRaw = r.length > 1 ? r[1].toString() : "";
        final type = designationRaw.toUpperCase().trim().replaceAll(RegExp(r"\s+"), "");
        final nombre = V.parseDouble(r.length > 6 ? r[6].toString() : "0");

        if (type.isEmpty || nombre <= 0) continue;

        hourdis.add({
          "type": type,
          "nombre": nombre,
        });
        continue;
      }
    }

    if (poutrelles.isEmpty) {
      poutrelles.add({"type": "", "longueur": 0.0, "etrier": 0.0, "nombre": 0.0});
    }
    if (hourdis.isEmpty) {
      hourdis.add({"type": "", "nombre": 0.0});
    }

    // ✅ Log AU BON ENDROIT
    debugPrint("CSV: poutrelles=${poutrelles.length}, hourdis=${hourdis.length}");
    if (poutrelles.isNotEmpty) debugPrint("CSV sample poutrelle: ${poutrelles.first}");
    if (hourdis.isNotEmpty) debugPrint("CSV sample hourdis: ${hourdis.first}");
  }

  Future<void> generate() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      if (clientCtrl.text.trim().isEmpty || chantierCtrl.text.trim().isEmpty) {
        throw Exception("Client et chantier obligatoires.");
      }

      if (mode == SaisieMode.csv) {
        await loadCsvToLines();
      }

      final input = DevisInput(
        codeClient: codeClientCtrl.text.trim(),
        client: clientCtrl.text.trim(),
        chantier: chantierCtrl.text.trim(),
        distanceKm: d(distanceCtrl),
        modeTransport: modeTransport,
        transportMode: transportMode,
        transportPoutrelleManuel: d(transportPoutCtrl),
        transportHourdisManuel: d(transportHourdisCtrl),
        remisePoutrelle: d(remisePoutCtrl),
        remiseHourdis: d(remiseHourdisCtrl),
        prixCt: d(prixCtCtrl),
        prixTreillis: d(prixTreillisCtrl),
        surfaceCt: d(surfaceCtCtrl),
        surfaceTs: d(surfaceTsCtrl),
        poutrelles: List<Map<String, dynamic>>.from(poutrelles),
        hourdis: List<Map<String, dynamic>>.from(hourdis),
      );

      final settings = context.read<SettingsController>();
      final devis = EngineService.computeDevis(input: input, settings: settings);

      // ✅ Log AU BON ENDROIT
      debugPrint("DEVIS: lignes=${devis.lignes.length}, totalHT=${devis.totalHt}");

      final devisCtrl = context.read<DevisController>();
      devisCtrl.setCurrent(devis);
      await devisCtrl.saveToHistory(devis);

      if (!mounted) return;
      Navigator.pushNamed(context, Routes.devisPreview);
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasManual = mode == SaisieMode.manuel;

    return Scaffold(
      appBar: AppBar(title: const Text("Nouveau devis")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            if (error != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),

            SectionCard(
              title: "Mode de saisie",
              child: Row(
                children: [
                  Expanded(
                    child: RadioListTile<SaisieMode>(
                      value: SaisieMode.manuel,
                      groupValue: mode,
                      onChanged: (v) => setState(() => mode = v!),
                      title: const Text("Manuel"),
                    ),
                  ),
                  Expanded(
                    child: RadioListTile<SaisieMode>(
                      value: SaisieMode.csv,
                      groupValue: mode,
                      onChanged: (v) => setState(() => mode = v!),
                      title: const Text("CSV"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            SectionCard(
              title: "Informations client",
              child: Column(
                children: [
                  LabeledField(
                    label: "Code client",
                    controller: codeClientCtrl,
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: "Client",
                    controller: clientCtrl,
                  ),
                  const SizedBox(height: 10),
                  LabeledField(
                    label: "Chantier",
                    controller: chantierCtrl,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            SectionCard(
              title: "Transport",
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: modeTransport,
                          items: const [
                            DropdownMenuItem(value: "depart", child: Text("Départ usine")),
                            DropdownMenuItem(value: "rendu", child: Text("Rendu chantier")),
                          ],
                          onChanged: (v) => setState(() => modeTransport = v ?? "depart"),
                          decoration: const InputDecoration(labelText: "Mode"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LabeledField(
                          label: "Distance (km)",
                          controller: distanceCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: transportMode,
                    items: const [
                      DropdownMenuItem(value: "auto", child: Text("Auto")),
                      DropdownMenuItem(value: "manuel", child: Text("Manuel")),
                    ],
                    onChanged: (v) => setState(() => transportMode = v ?? "auto"),
                    decoration: const InputDecoration(labelText: "Calcul transport"),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: LabeledField(
                          label: "Transport / ml poutrelle (manuel)",
                          controller: transportPoutCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LabeledField(
                          label: "Transport / u hourdis (manuel)",
                          controller: transportHourdisCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            SectionCard(
              title: "Remises & options",
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: LabeledField(
                          label: "Remise poutrelles (%)",
                          controller: remisePoutCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LabeledField(
                          label: "Remise hourdis (%)",
                          controller: remiseHourdisCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: LabeledField(
                          label: "Prix contrôle technique (DH/m²)",
                          controller: prixCtCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LabeledField(
                          label: "Surface CT (m²)",
                          controller: surfaceCtCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: LabeledField(
                          label: "Prix treillis (DH/u)",
                          controller: prixTreillisCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LabeledField(
                          label: "Surface TS (m²)",
                          controller: surfaceTsCtrl,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            if (mode == SaisieMode.csv)
              SectionCard(
                title: "Import CSV",
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElevatedButton.icon(
                      onPressed: pickCsv,
                      icon: const Icon(Icons.upload_file),
                      label: const Text("Choisir CSV"),
                    ),
                    const SizedBox(height: 8),
                    Text(csvPath ?? "Aucun fichier sélectionné"),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            LoadingButton(
              loading: loading,
              onPressed: generate,
              text: "Générer le devis",
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}