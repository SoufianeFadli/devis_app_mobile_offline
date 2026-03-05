import 'dart:math';
import '../core/constants.dart';
import '../core/formatters.dart';
import '../models/devis_input.dart';
import '../models/devis_line.dart';
import '../models/devis_result.dart';
import '../state/settings_controller.dart';

class EngineService {
  static const Map<String, double> priceStdPoutrelleMl = {
    "113": 28.89,
    "114": 33.33,
    "115": 38.89,
    "135": 51.11,
    "157": 64.44,
  };

  static const Map<String, double> priceStdHourdisU = {
    "H8": 4.00,
    "H12": 4.11,
    "H16": 5.47,
    "H20": 6.40,
    "H25": 7.73,
    "H30": 9.07,
  };

  static const Map<String, double> weightPoutrelleMlKg = {
    "113": 18.0,
    "114": 18.0,
    "115": 19.0,
    "135": 22.0,
    "157": 32.0,
  };

  static const Map<String, double> weightHourdisUKg = {
    "H8": 10.0,
    "H12": 12.0,
    "H16": 14.0,
    "H20": 15.0,
    "H25": 20.0,
    "H30": 25.0,
  };

  static double _flt(dynamic x) {
    if (x == null) return 0.0;
    if (x is num) return x.toDouble();
    return double.tryParse(x.toString().replaceAll(',', '.')) ?? 0.0;
  }

  // ✅ NORMALISATION (clé du bug PU=0)
  static String _normPoutrelleType(dynamic v) {
    var s = (v ?? "").toString().trim();
    s = s.replaceAll(RegExp(r"\.0$"), "");     // "113.0" -> "113"
    s = s.replaceAll(RegExp(r"\s+"), "");      // enlève espaces/retours
    return s;
  }

  static String _normHourdisType(dynamic v) {
    var s = (v ?? "").toString().toUpperCase().trim();
    s = s.replaceAll(RegExp(r"\s+"), "");
    return s;
  }

  static ({
    double totalMlP,
    double poidsP,
    double totalUH,
    double poidsH,
    double poidsTotal
  }) _computePoids(
    List<Map<String, dynamic>> poutrelles,
    List<Map<String, dynamic>> hourdis,
  ) {
    double totalMlP = 0.0;
    double poidsP = 0.0;

    for (final p in poutrelles) {
      final t = _normPoutrelleType(p["type"]);
      final longueur = _flt(p["longueur"]);
      final nb = _flt(p["nombre"]);
      if (t.isEmpty || longueur <= 0 || nb <= 0) continue;

      final ml = longueur * nb;
      totalMlP += ml;

      final poidsMl = weightPoutrelleMlKg[t] ?? 0.0;
      poidsP += ml * poidsMl;
    }

    double totalUH = 0.0;
    double poidsH = 0.0;

    for (final h in hourdis) {
      final t = _normHourdisType(h["type"]);
      final qte = _flt(h["nombre"]);
      if (t.isEmpty || qte <= 0) continue;

      totalUH += qte;
      final poidsU = weightHourdisUKg[t] ?? 0.0;
      poidsH += qte * poidsU;
    }

    final poidsTotal = poidsP + poidsH;
    return (
      totalMlP: totalMlP,
      poidsP: poidsP,
      totalUH: totalUH,
      poidsH: poidsH,
      poidsTotal: poidsTotal
    );
  }

  static Map<String, double> simulateTransport({
    required List<Map<String, dynamic>> poutrelles,
    required List<Map<String, dynamic>> hourdis,
    required double distanceKm,
    required String modeTransport,
    required String transportMode,
    required double transportPoutrelleManuel,
    required double transportHourdisManuel,
    required double dieselFactor,
  }) {
    distanceKm = _flt(distanceKm);
    final w = _computePoids(poutrelles, hourdis);

    final result = <String, double>{
      "poids_total": w.poidsTotal,
      "poids_poutrelles": w.poidsP,
      "poids_hourdis": w.poidsH,
      "total_ml_poutrelles": w.totalMlP,
      "total_u_hourdis": w.totalUH,
      "nb_camions": 0.0,
      "prix_camion_auto": 0.0,
      "transport_total_auto": 0.0,
      "transport_par_ml_auto": 0.0,
      "transport_par_hourdis_auto": 0.0,
      "transport_par_ml_effectif": 0.0,
      "transport_par_hourdis_effectif": 0.0,
      "transport_total_effectif": 0.0,
    };

    if (modeTransport != "rendu") return result;
    if (w.poidsTotal <= 0 || distanceKm <= 0) return result;

    final nbCamions = (w.poidsTotal / 17000.0).ceilToDouble();
    result["nb_camions"] = nbCamions;

    final prixCamion =
        ((distanceKm * 2.0 * 0.4 * dieselFactor) + 200.0) * 1.05;
    result["prix_camion_auto"] = prixCamion;

    final transportTotalAuto = nbCamions * prixCamion;
    result["transport_total_auto"] = transportTotalAuto;

    double transportParMlAuto = 0.0;
    if (w.totalMlP > 0 && w.poidsP > 0) {
      transportParMlAuto =
          (w.poidsP * transportTotalAuto) / (w.poidsTotal * w.totalMlP);
    }

    double transportParHourdisAuto = 0.0;
    if (w.totalUH > 0 && w.poidsH > 0) {
      transportParHourdisAuto =
          (w.poidsH * transportTotalAuto) / (w.poidsTotal * w.totalUH);
    }

    result["transport_par_ml_auto"] = transportParMlAuto;
    result["transport_par_hourdis_auto"] = transportParHourdisAuto;

    double trMl;
    double trH;

    if (transportMode == "auto") {
      trMl = transportParMlAuto;
      trH = transportParHourdisAuto;
    } else {
      trMl = max(0.0, _flt(transportPoutrelleManuel));
      trH = max(0.0, _flt(transportHourdisManuel));
    }

    result["transport_par_ml_effectif"] = trMl;
    result["transport_par_hourdis_effectif"] = trH;
    result["transport_total_effectif"] = trMl * w.totalMlP + trH * w.totalUH;

    return result;
  }

  static DevisResult computeDevis({
    required DevisInput input,
    required SettingsController settings,
  }) {
    final lignes = <DevisLine>[];
    double totalHt = 0.0;

    final infoTr = simulateTransport(
      poutrelles: input.poutrelles,
      hourdis: input.hourdis,
      distanceKm: input.distanceKm,
      modeTransport: input.modeTransport,
      transportMode: input.transportMode,
      transportPoutrelleManuel: input.transportPoutrelleManuel,
      transportHourdisManuel: input.transportHourdisManuel,
      dieselFactor: settings.state.dieselFactor,
    );

    final trMl = infoTr["transport_par_ml_effectif"] ?? 0.0;
    final trH = infoTr["transport_par_hourdis_effectif"] ?? 0.0;

    double totalEtriersGlobal = 0.0;

    for (final p in input.poutrelles) {
      final t = _normPoutrelleType(p["type"]);
      final longueur = _flt(p["longueur"]);
      final nb = _flt(p["nombre"]);
      final etrier = _flt(p["etrier"]);

      if (t.isEmpty || longueur <= 0 || nb <= 0) continue;

      final baseMl = priceStdPoutrelleMl[t] ?? 0.0;

      // ✅ petit debug si un type n'est pas reconnu
      // if (baseMl == 0.0) debugPrint("Type poutrelle inconnu: '$t' (raw=${p["type"]})");

      final baseMlRemise = baseMl * (1.0 - input.remisePoutrelle / 100.0);

      final prixMl = baseMlRemise + trMl;
      final prix = prixMl * longueur; // ✅ PU pièce
      final total = prix * nb;

      lignes.add(
        DevisLine(
          type: t,
          longueur: double.parse(longueur.toStringAsFixed(2)),
          etrier: etrier > 0 ? etrier.toInt() : null,
          nombre: nb.toInt(),
          prix: double.parse(prix.toStringAsFixed(3)),
          total: double.parse(total.toStringAsFixed(2)),
        ),
      );

      totalHt += total;
      totalEtriersGlobal += nb * etrier * 2.0;
    }

    if (totalEtriersGlobal > 0) {
      final qte = totalEtriersGlobal;
      final prixEtrier = settings.state.etrierStdPrice *
          (1.0 - input.remisePoutrelle / 100.0);
      final totalE = qte * prixEtrier;

      lignes.add(
        DevisLine(
          type: "ETRIERS",
          longueur: null,
          etrier: null,
          nombre: qte.toInt(),
          prix: double.parse(prixEtrier.toStringAsFixed(4)),
          total: double.parse(totalE.toStringAsFixed(2)),
        ),
      );

      totalHt += totalE;
    }

    for (final h in input.hourdis) {
      final t = _normHourdisType(h["type"]);
      final qte = _flt(h["nombre"]);
      if (t.isEmpty || qte <= 0) continue;

      final baseU = priceStdHourdisU[t] ?? 0.0;
      final baseURemise = baseU * (1.0 - input.remiseHourdis / 100.0);

      final prixU = baseURemise + trH;
      final total = prixU * qte;

      lignes.add(
        DevisLine(
          type: t,
          longueur: null,
          etrier: null,
          nombre: qte.toInt(),
          prix: double.parse(prixU.toStringAsFixed(3)),
          total: double.parse(total.toStringAsFixed(2)),
        ),
      );

      totalHt += total;
    }

    if (input.surfaceCt > 0 && input.prixCt > 0) {
      final totalCt = input.surfaceCt * input.prixCt;

      lignes.add(
        DevisLine(
          type: "CONTROLE TECHNIQUE",
          longueur: null,
          etrier: null,
          nombre: double.parse(input.surfaceCt.toStringAsFixed(2)),
          prix: double.parse(input.prixCt.toStringAsFixed(3)),
          total: double.parse(totalCt.toStringAsFixed(2)),
        ),
      );

      totalHt += totalCt;
    }

    if (input.surfaceTs > 0 && input.prixTreillis > 0) {
      final nbTs = (input.surfaceTs / 10.0).ceil();
      final totalTr = nbTs * input.prixTreillis;

      lignes.add(
        DevisLine(
          type: "TREILLES SOUDEES",
          longueur: null,
          etrier: null,
          nombre: nbTs,
          prix: double.parse(input.prixTreillis.toStringAsFixed(3)),
          total: double.parse(totalTr.toStringAsFixed(2)),
        ),
      );

      totalHt += totalTr;
    }

    final tva = double.parse((totalHt * AppConst.tvaRate).toStringAsFixed(2));
    final totalTtc = double.parse((totalHt + tva).toStringAsFixed(2));

    final ref = _makeRef();
    final date = Fmt.todayFr();

    return DevisResult(
      refDevis: ref,
      dateDevis: date,
      client: input.client,
      chantier: input.chantier,
      codeClient: input.codeClient,
      totalHt: double.parse(totalHt.toStringAsFixed(2)),
      tva: tva,
      totalTtc: totalTtc,
      lignes: lignes,
      transportTotalAuto:
          double.parse((infoTr["transport_total_auto"] ?? 0.0).toStringAsFixed(2)),
      transportTotalChoisi:
          double.parse((infoTr["transport_total_effectif"] ?? 0.0).toStringAsFixed(2)),
      transportParMl:
          double.parse((infoTr["transport_par_ml_effectif"] ?? 0.0).toStringAsFixed(4)),
      transportParHourdis:
          double.parse((infoTr["transport_par_hourdis_effectif"] ?? 0.0).toStringAsFixed(4)),
      nbCamions: infoTr["nb_camions"] ?? 0.0,
      poidsTotal:
          double.parse((infoTr["poids_total"] ?? 0.0).toStringAsFixed(2)),
      input: input,
      validite: AppConst.defaultValidite,
    );
  }

  static String _makeRef() {
    final now = DateTime.now();
    final y = now.year.toString().substring(2);
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return "D$y$m$d$hh$mm";
  }
}