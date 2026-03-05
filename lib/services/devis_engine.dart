import 'dart:math';

class EnginePrices {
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

  static const double etrierStdPrice = 0.89;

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
}

double _flt(dynamic x) {
  if (x == null) return 0.0;
  if (x is num) return x.toDouble();
  return double.tryParse(x.toString()) ?? 0.0;
}

class PoutrelleItem {
  String type; // 113/114...
  double longueur; // ml
  double etrier; // nb après F
  double nombre; // qte

  PoutrelleItem({
    required this.type,
    required this.longueur,
    required this.etrier,
    required this.nombre,
  });
}

class HourdisItem {
  String type; // H12...
  double nombre; // qte

  HourdisItem({required this.type, required this.nombre});
}

class DevisLine {
  String type;
  dynamic longueur; // double ou ""
  dynamic etrier;   // int ou ""
  dynamic nombre;   // int/double
  double prix;      // PU HT
  double total;     // total ligne

  DevisLine({
    required this.type,
    required this.longueur,
    required this.etrier,
    required this.nombre,
    required this.prix,
    required this.total,
  });

  Map<String, dynamic> toJson() => {
    "type": type,
    "longueur": longueur,
    "etrier": etrier,
    "nombre": nombre,
    "prix": prix,
    "total": total,
  };

  static DevisLine fromJson(Map<String, dynamic> j) => DevisLine(
    type: (j["type"] ?? "").toString(),
    longueur: j["longueur"],
    etrier: j["etrier"],
    nombre: j["nombre"],
    prix: _flt(j["prix"]),
    total: _flt(j["total"]),
  );
}

class DevisResultFull {
  List<DevisLine> lignes;
  double totalHt;
  double tva;
  double totalTtc;

  // transport debug/affichage
  double transportTotalAuto;
  double transportTotalChoisi;
  double transportParMl;
  double transportParHourdis;
  double nbCamions;
  double poidsTotal;
  double poidsPoutrelles;
  double poidsHourdis;

  DevisResultFull({
    required this.lignes,
    required this.totalHt,
    required this.tva,
    required this.totalTtc,
    required this.transportTotalAuto,
    required this.transportTotalChoisi,
    required this.transportParMl,
    required this.transportParHourdis,
    required this.nbCamions,
    required this.poidsTotal,
    required this.poidsPoutrelles,
    required this.poidsHourdis,
  });

  Map<String, dynamic> toJson() => {
    "lignes": lignes.map((e) => e.toJson()).toList(),
    "total_ht": totalHt,
    "tva": tva,
    "total_ttc": totalTtc,
    "transport_total_auto": transportTotalAuto,
    "transport_total_choisi": transportTotalChoisi,
    "transport_par_ml": transportParMl,
    "transport_par_hourdis": transportParHourdis,
    "nb_camions": nbCamions,
    "poids_total": poidsTotal,
    "poids_poutrelles": poidsPoutrelles,
    "poids_hourdis": poidsHourdis,
  };

  static DevisResultFull fromJson(Map<String, dynamic> j) => DevisResultFull(
    lignes: (j["lignes"] as List? ?? []).map((e) => DevisLine.fromJson(Map<String, dynamic>.from(e))).toList(),
    totalHt: _flt(j["total_ht"]),
    tva: _flt(j["tva"]),
    totalTtc: _flt(j["total_ttc"]),
    transportTotalAuto: _flt(j["transport_total_auto"]),
    transportTotalChoisi: _flt(j["transport_total_choisi"]),
    transportParMl: _flt(j["transport_par_ml"]),
    transportParHourdis: _flt(j["transport_par_hourdis"]),
    nbCamions: _flt(j["nb_camions"]),
    poidsTotal: _flt(j["poids_total"]),
    poidsPoutrelles: _flt(j["poids_poutrelles"]),
    poidsHourdis: _flt(j["poids_hourdis"]),
  );
}

class TransportInfo {
  double poidsTotal;
  double poidsPoutrelles;
  double poidsHourdis;
  double totalMlPoutrelles;
  double totalUHourdis;
  double nbCamions;
  double prixCamionAuto;
  double transportTotalAuto;
  double transportParMlAuto;
  double transportParHourdisAuto;
  double transportParMlEffectif;
  double transportParHourdisEffectif;
  double transportTotalEffectif;

  TransportInfo({
    required this.poidsTotal,
    required this.poidsPoutrelles,
    required this.poidsHourdis,
    required this.totalMlPoutrelles,
    required this.totalUHourdis,
    required this.nbCamions,
    required this.prixCamionAuto,
    required this.transportTotalAuto,
    required this.transportParMlAuto,
    required this.transportParHourdisAuto,
    required this.transportParMlEffectif,
    required this.transportParHourdisEffectif,
    required this.transportTotalEffectif,
  });
}

class DevisEngine {
  static TransportInfo simulateTransport({
    required List<PoutrelleItem> poutrelles,
    required List<HourdisItem> hourdis,
    required double distanceKm,
    required String modeTransport,   // depart|rendu
    required String transportMode,   // auto|manuel
    required double transportPoutrelleManuel,
    required double transportHourdisManuel,
  }) {
    distanceKm = _flt(distanceKm);

    double totalMlP = 0.0;
    double poidsP = 0.0;
    for (final p in poutrelles) {
      final t = p.type.trim();
      final longueur = _flt(p.longueur);
      final nb = _flt(p.nombre);
      if (t.isEmpty || longueur <= 0 || nb <= 0) continue;
      final ml = longueur * nb;
      totalMlP += ml;
      final poidsMl = EnginePrices.weightPoutrelleMlKg[t] ?? 0.0;
      poidsP += ml * poidsMl;
    }

    double totalUH = 0.0;
    double poidsH = 0.0;
    for (final h in hourdis) {
      final t = h.type.toUpperCase().trim();
      final qte = _flt(h.nombre);
      if (t.isEmpty || qte <= 0) continue;
      totalUH += qte;
      final poidsU = EnginePrices.weightHourdisUKg[t] ?? 0.0;
      poidsH += qte * poidsU;
    }

    final poidsTotal = poidsP + poidsH;

    // defaults
    double nbCamions = 0;
    double prixCamionAuto = 0;
    double transportTotalAuto = 0;
    double trMlAuto = 0;
    double trHAuto = 0;

    double trMlEff = 0;
    double trHEff = 0;
    double transportTotalEff = 0;

    if (modeTransport != "rendu" || poidsTotal <= 0 || distanceKm <= 0) {
      return TransportInfo(
        poidsTotal: poidsTotal,
        poidsPoutrelles: poidsP,
        poidsHourdis: poidsH,
        totalMlPoutrelles: totalMlP,
        totalUHourdis: totalUH,
        nbCamions: 0,
        prixCamionAuto: 0,
        transportTotalAuto: 0,
        transportParMlAuto: 0,
        transportParHourdisAuto: 0,
        transportParMlEffectif: 0,
        transportParHourdisEffectif: 0,
        transportTotalEffectif: 0,
      );
    }

    nbCamions = (poidsTotal / 17000.0).ceilToDouble();

    // Formule : ((distance*2*0.4*11)+200)*1.05
    prixCamionAuto = ((distanceKm * 2.0 * 0.4 * 11.0) + 200.0) * 1.05;
    transportTotalAuto = nbCamions * prixCamionAuto;

    if (totalMlP > 0 && poidsP > 0) {
      trMlAuto = (poidsP * transportTotalAuto) / (poidsTotal * totalMlP);
    }
    if (totalUH > 0 && poidsH > 0) {
      trHAuto = (poidsH * transportTotalAuto) / (poidsTotal * totalUH);
    }

    if (transportMode == "auto") {
      trMlEff = trMlAuto;
      trHEff = trHAuto;
    } else {
      trMlEff = max(0.0, _flt(transportPoutrelleManuel));
      trHEff = max(0.0, _flt(transportHourdisManuel));
    }

    transportTotalEff = trMlEff * totalMlP + trHEff * totalUH;

    return TransportInfo(
      poidsTotal: poidsTotal,
      poidsPoutrelles: poidsP,
      poidsHourdis: poidsH,
      totalMlPoutrelles: totalMlP,
      totalUHourdis: totalUH,
      nbCamions: nbCamions,
      prixCamionAuto: prixCamionAuto,
      transportTotalAuto: transportTotalAuto,
      transportParMlAuto: trMlAuto,
      transportParHourdisAuto: trHAuto,
      transportParMlEffectif: trMlEff,
      transportParHourdisEffectif: trHEff,
      transportTotalEffectif: transportTotalEff,
    );
  }

  static DevisResultFull computeDevis({
    required List<PoutrelleItem> poutrelles,
    required List<HourdisItem> hourdis,
    required double surfaceCt,
    required double surfaceTs,
    required double remisePoutrelle,
    required double remiseHourdis,
    required double prixCt,
    required double prixTreillis,
    required String modeTransport, // depart|rendu
    required String transportMode, // auto|manuel
    required double distanceKm,
    required double transportPoutrelleManuel,
    required double transportHourdisManuel,
  }) {
    final lignes = <DevisLine>[];
    double totalHt = 0.0;

    final trInfo = simulateTransport(
      poutrelles: poutrelles,
      hourdis: hourdis,
      distanceKm: distanceKm,
      modeTransport: modeTransport,
      transportMode: transportMode,
      transportPoutrelleManuel: transportPoutrelleManuel,
      transportHourdisManuel: transportHourdisManuel,
    );

    final trMl = trInfo.transportParMlEffectif;
    final trH = trInfo.transportParHourdisEffectif;

    double totalEtriersGlobal = 0.0;

    for (final p in poutrelles) {
      final t = p.type.trim();
      final longueur = _flt(p.longueur);
      final nb = _flt(p.nombre);
      final etrier = _flt(p.etrier);

      if (t.isEmpty || longueur <= 0 || nb <= 0) continue;

      final baseMl = EnginePrices.priceStdPoutrelleMl[t] ?? 0.0;
      final baseMlRemise = baseMl * (1.0 - remisePoutrelle / 100.0);

      final prixMl = baseMlRemise + trMl;
      final prix = prixMl * longueur;
      final total = prix * nb;

      lignes.add(DevisLine(
        type: t,
        longueur: double.parse(longueur.toStringAsFixed(2)),
        etrier: etrier > 0 ? etrier.toInt() : "",
        nombre: nb.toInt(),
        prix: double.parse(prix.toStringAsFixed(3)),
        total: double.parse(total.toStringAsFixed(2)),
      ));

      totalHt += total;
      totalEtriersGlobal += nb * etrier * 2.0;
    }

    if (totalEtriersGlobal > 0) {
      final prixEtrier = EnginePrices.etrierStdPrice * (1.0 - remisePoutrelle / 100.0);
      final totalE = totalEtriersGlobal * prixEtrier;

      lignes.add(DevisLine(
        type: "ETRIERS",
        longueur: "",
        etrier: "",
        nombre: totalEtriersGlobal.toInt(),
        prix: double.parse(prixEtrier.toStringAsFixed(4)),
        total: double.parse(totalE.toStringAsFixed(2)),
      ));

      totalHt += totalE;
    }

    for (final h in hourdis) {
      final t = h.type.toUpperCase().trim();
      final qte = _flt(h.nombre);
      if (t.isEmpty || qte <= 0) continue;

      final baseU = EnginePrices.priceStdHourdisU[t] ?? 0.0;
      final baseURemise = baseU * (1.0 - remiseHourdis / 100.0);

      final prixU = baseURemise + trH;
      final total = prixU * qte;

      lignes.add(DevisLine(
        type: t,
        longueur: "",
        etrier: "",
        nombre: qte.toInt(),
        prix: double.parse(prixU.toStringAsFixed(3)),
        total: double.parse(total.toStringAsFixed(2)),
      ));

      totalHt += total;
    }

    surfaceCt = _flt(surfaceCt);
    if (surfaceCt > 0 && prixCt > 0) {
      final totalCt = surfaceCt * prixCt;
      lignes.add(DevisLine(
        type: "CONTROLE TECHNIQUE",
        longueur: "",
        etrier: "",
        nombre: double.parse(surfaceCt.toStringAsFixed(2)),
        prix: double.parse(prixCt.toStringAsFixed(3)),
        total: double.parse(totalCt.toStringAsFixed(2)),
      ));
      totalHt += totalCt;
    }

    surfaceTs = _flt(surfaceTs);
    if (surfaceTs > 0 && prixTreillis > 0) {
      final nbTs = (surfaceTs / 10.0).ceil();
      final totalTr = nbTs * prixTreillis;
      lignes.add(DevisLine(
        type: "TREILLES SOUDEES",
        longueur: "",
        etrier: "",
        nombre: nbTs,
        prix: double.parse(prixTreillis.toStringAsFixed(3)),
        total: double.parse(totalTr.toStringAsFixed(2)),
      ));
      totalHt += totalTr;
    }

    final tva = double.parse((totalHt * 0.20).toStringAsFixed(2));
    final ttc = double.parse((totalHt + tva).toStringAsFixed(2));

    return DevisResultFull(
      lignes: lignes,
      totalHt: double.parse(totalHt.toStringAsFixed(2)),
      tva: tva,
      totalTtc: ttc,
      transportTotalAuto: double.parse(trInfo.transportTotalAuto.toStringAsFixed(2)),
      transportTotalChoisi: double.parse(trInfo.transportTotalEffectif.toStringAsFixed(2)),
      transportParMl: double.parse(trInfo.transportParMlEffectif.toStringAsFixed(4)),
      transportParHourdis: double.parse(trInfo.transportParHourdisEffectif.toStringAsFixed(4)),
      nbCamions: trInfo.nbCamions,
      poidsTotal: double.parse(trInfo.poidsTotal.toStringAsFixed(2)),
      poidsPoutrelles: double.parse(trInfo.poidsPoutrelles.toStringAsFixed(2)),
      poidsHourdis: double.parse(trInfo.poidsHourdis.toStringAsFixed(2)),
    );
  }
}