import 'package:flutter/material.dart';
import '../core/formatters.dart';
import '../core/formatters.dart';
class MoneyText extends StatelessWidget {
  final num value;
  final TextStyle? style;

  const MoneyText(this.value, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    return Text(Fmt.dh(value), style: style);
  }
}