class DevisLine {
  final String type;
  final double? longueur;
  final int? etrier;
  final num nombre;
  final double prix;
  final double total;

  const DevisLine({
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

  factory DevisLine.fromJson(Map<String, dynamic> j) => DevisLine(
        type: (j["type"] ?? "").toString(),
        longueur: (j["longueur"] is num) ? (j["longueur"] as num).toDouble() : null,
        etrier: (j["etrier"] is num) ? (j["etrier"] as num).toInt() : null,
        nombre: (j["nombre"] is num) ? (j["nombre"] as num) : 0,
        prix: (j["prix"] as num?)?.toDouble() ?? 0.0,
        total: (j["total"] as num?)?.toDouble() ?? 0.0,
      );
}