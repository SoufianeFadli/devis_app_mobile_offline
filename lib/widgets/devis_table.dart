import 'package:flutter/material.dart';
import '../models/devis_line.dart';

class DevisTable extends StatelessWidget {
  final List<DevisLine> lignes;
  const DevisTable({super.key, required this.lignes});

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2.2),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(0.8),
        3: FlexColumnWidth(1),
        4: FlexColumnWidth(1.2),
        5: FlexColumnWidth(1.2),
      },
      border: TableBorder.all(color: Colors.black12),
      children: [
        const TableRow(
          decoration: BoxDecoration(color: Color(0xFFEFEFEF)),
          children: [
            Padding(
              padding: EdgeInsets.all(6),
              child: Text("Désignation", style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: EdgeInsets.all(6),
              child: Text("Long.", style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: EdgeInsets.all(6),
              child: Text("Etr.", style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: EdgeInsets.all(6),
              child: Text("Qté", style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: EdgeInsets.all(6),
              child: Text("PU", style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: EdgeInsets.all(6),
              child: Text("Total", style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        ...lignes.map((l) {
          return TableRow(
            children: [
              Padding(padding: const EdgeInsets.all(6), child: Text(l.type)),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(l.longueur?.toStringAsFixed(2) ?? "", textAlign: TextAlign.right),
              ),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(l.etrier?.toString() ?? "", textAlign: TextAlign.right),
              ),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(l.nombre.toString(), textAlign: TextAlign.right),
              ),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(l.prix.toStringAsFixed(3), textAlign: TextAlign.right),
              ),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(l.total.toStringAsFixed(2), textAlign: TextAlign.right),
              ),
            ],
          );
        }),
      ],
    );
  }
}