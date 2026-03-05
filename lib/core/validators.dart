class V {
  static String? requiredText(String? v, {String msg = "Champ obligatoire"}) {
    if (v == null || v.trim().isEmpty) return msg;
    return null;
  }

  static double parseDouble(String s) {
    return double.tryParse(s.replaceAll(',', '.').trim()) ?? 0.0;
  }
}