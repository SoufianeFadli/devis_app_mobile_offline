class AppSettings {
  final String pin;
  final double etrierStdPrice;
  final double dieselFactor; // "11" configurable

  const AppSettings({
    required this.pin,
    required this.etrierStdPrice,
    required this.dieselFactor,
  });

  static AppSettings defaults() => const AppSettings(
        pin: "",
        etrierStdPrice: 0.89,
        dieselFactor: 11.0,
      );

  AppSettings copyWith({
    String? pin,
    double? etrierStdPrice,
    double? dieselFactor,
  }) {
    return AppSettings(
      pin: pin ?? this.pin,
      etrierStdPrice: etrierStdPrice ?? this.etrierStdPrice,
      dieselFactor: dieselFactor ?? this.dieselFactor,
    );
  }

  Map<String, dynamic> toJson() => {
        "pin": pin,
        "etrierStdPrice": etrierStdPrice,
        "dieselFactor": dieselFactor,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        pin: (j["pin"] ?? "").toString(),
        etrierStdPrice: (j["etrierStdPrice"] as num?)?.toDouble() ?? 0.89,
        dieselFactor: (j["dieselFactor"] as num?)?.toDouble() ?? 11.0,
      );
}