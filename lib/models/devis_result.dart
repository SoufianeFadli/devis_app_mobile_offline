import 'devis_input.dart';
import 'devis_line.dart';

class DevisResult {
  final String refDevis;
  final String dateDevis;

  final String client;
  final String chantier;
  final String codeClient;

  final double totalHt;
  final double tva;
  final double totalTtc;

  final List<DevisLine> lignes;

  final double transportTotalAuto;
  final double transportTotalChoisi;
  final double transportParMl;
  final double transportParHourdis;
  final double nbCamions;
  final double poidsTotal;

  final DevisInput input;
  final String validite;

  const DevisResult({
    required this.refDevis,
    required this.dateDevis,
    required this.client,
    required this.chantier,
    required this.codeClient,
    required this.totalHt,
    required this.tva,
    required this.totalTtc,
    required this.lignes,
    required this.transportTotalAuto,
    required this.transportTotalChoisi,
    required this.transportParMl,
    required this.transportParHourdis,
    required this.nbCamions,
    required this.poidsTotal,
    required this.input,
    required this.validite,
  });

  Map<String, dynamic> toJson() => {
        "ref_devis": refDevis,
        "date_devis": dateDevis,
        "client": client,
        "chantier": chantier,
        "code_client": codeClient,
        "total_ht": totalHt,
        "tva": tva,
        "total_ttc": totalTtc,
        "lignes": lignes.map((e) => e.toJson()).toList(),
        "transport_total_auto": transportTotalAuto,
        "transport_total_choisi": transportTotalChoisi,
        "transport_par_ml": transportParMl,
        "transport_par_hourdis": transportParHourdis,
        "nb_camions": nbCamions,
        "poids_total": poidsTotal,
        "input": input.toJson(),
        "validite": validite,
      };

  factory DevisResult.fromJson(Map<String, dynamic> j) => DevisResult(
        refDevis: (j["ref_devis"] ?? "").toString(),
        dateDevis: (j["date_devis"] ?? "").toString(),
        client: (j["client"] ?? "").toString(),
        chantier: (j["chantier"] ?? "").toString(),
        codeClient: (j["code_client"] ?? "").toString(),
        totalHt: (j["total_ht"] as num?)?.toDouble() ?? 0.0,
        tva: (j["tva"] as num?)?.toDouble() ?? 0.0,
        totalTtc: (j["total_ttc"] as num?)?.toDouble() ?? 0.0,
        lignes: ((j["lignes"] as List?) ?? [])
            .map((e) => DevisLine.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        transportTotalAuto: (j["transport_total_auto"] as num?)?.toDouble() ?? 0.0,
        transportTotalChoisi:
            (j["transport_total_choisi"] as num?)?.toDouble() ?? 0.0,
        transportParMl: (j["transport_par_ml"] as num?)?.toDouble() ?? 0.0,
        transportParHourdis:
            (j["transport_par_hourdis"] as num?)?.toDouble() ?? 0.0,
        nbCamions: (j["nb_camions"] as num?)?.toDouble() ?? 0.0,
        poidsTotal: (j["poids_total"] as num?)?.toDouble() ?? 0.0,
        input: DevisInput.fromJson((j["input"] as Map).cast<String, dynamic>()),
        validite: (j["validite"] ?? "30 jours").toString(),
      );
}