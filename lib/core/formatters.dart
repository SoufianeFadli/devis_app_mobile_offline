import 'package:intl/intl.dart';

class Fmt {
  static final _dh = NumberFormat.currency(locale: 'fr_FR', symbol: 'DH', decimalDigits: 2);
  static final _date = DateFormat('dd/MM/yyyy');

  static String dh(num v) => _dh.format(v);
  static String n(num v, {int digits = 2}) => v.toStringAsFixed(digits);
  static String todayFr() => _date.format(DateTime.now());
  static String dateFr(DateTime d) => _date.format(d);
}