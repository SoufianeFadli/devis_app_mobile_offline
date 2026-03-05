class DevisInput {
  String codeClient;
  String client;
  String chantier;

  double distanceKm;
  String modeTransport; // depart|rendu
  String transportMode; // auto|manuel
  double transportPoutrelleManuel;
  double transportHourdisManuel;

  double remisePoutrelle;
  double remiseHourdis;
  double prixCt;
  double prixTreillis;

  double surfaceCt;
  double surfaceTs;

  List<Map<String, dynamic>> poutrelles; // type,longueur,etrier,nombre
  List<Map<String, dynamic>> hourdis; // type,nombre

  DevisInput({
    this.codeClient = "",
    this.client = "",
    this.chantier = "",
    this.distanceKm = 0.0,
    this.modeTransport = "depart",
    this.transportMode = "auto",
    this.transportPoutrelleManuel = 0.0,
    this.transportHourdisManuel = 0.0,
    this.remisePoutrelle = 30.0,
    this.remiseHourdis = 25.0,
    this.prixCt = 3.0,
    this.prixTreillis = 160.0,
    this.surfaceCt = 0.0,
    this.surfaceTs = 0.0,
    this.poutrelles = const [],
    this.hourdis = const [],
  });

  Map<String, dynamic> toJson() => {
        "code_client": codeClient,
        "client": client,
        "chantier": chantier,
        "distance_km": distanceKm,
        "mode_transport": modeTransport,
        "transport_mode": transportMode,
        "transport_poutrelle_manuel": transportPoutrelleManuel,
        "transport_hourdis_manuel": transportHourdisManuel,
        "remise_poutrelle": remisePoutrelle,
        "remise_hourdis": remiseHourdis,
        "prix_ct": prixCt,
        "prix_treillis": prixTreillis,
        "surface_ct": surfaceCt,
        "surface_ts": surfaceTs,
        "poutrelles": poutrelles,
        "hourdis": hourdis,
      };

  factory DevisInput.fromJson(Map<String, dynamic> j) => DevisInput(
        codeClient: (j["code_client"] ?? "").toString(),
        client: (j["client"] ?? "").toString(),
        chantier: (j["chantier"] ?? "").toString(),
        distanceKm: (j["distance_km"] as num?)?.toDouble() ?? 0.0,
        modeTransport: (j["mode_transport"] ?? "depart").toString(),
        transportMode: (j["transport_mode"] ?? "auto").toString(),
        transportPoutrelleManuel:
            (j["transport_poutrelle_manuel"] as num?)?.toDouble() ?? 0.0,
        transportHourdisManuel:
            (j["transport_hourdis_manuel"] as num?)?.toDouble() ?? 0.0,
        remisePoutrelle: (j["remise_poutrelle"] as num?)?.toDouble() ?? 0.0,
        remiseHourdis: (j["remise_hourdis"] as num?)?.toDouble() ?? 0.0,
        prixCt: (j["prix_ct"] as num?)?.toDouble() ?? 0.0,
        prixTreillis: (j["prix_treillis"] as num?)?.toDouble() ?? 0.0,
        surfaceCt: (j["surface_ct"] as num?)?.toDouble() ?? 0.0,
        surfaceTs: (j["surface_ts"] as num?)?.toDouble() ?? 0.0,
        poutrelles:
            (j["poutrelles"] as List?)?.cast<Map<String, dynamic>>() ?? const [],
        hourdis:
            (j["hourdis"] as List?)?.cast<Map<String, dynamic>>() ?? const [],
      );
}