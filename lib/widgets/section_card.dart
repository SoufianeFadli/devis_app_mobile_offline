import 'package:flutter/material.dart';

class SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  // ✅ ancien style: SectionCard(title: "...", child: ...)
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
  });

  // ✅ nouveau style: SectionCard("...", Widget)
  factory SectionCard.pos(String title, Widget child, {Key? key}) {
    return SectionCard(key: key, title: title, child: child);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}