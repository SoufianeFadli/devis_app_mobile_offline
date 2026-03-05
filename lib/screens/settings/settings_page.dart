import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/settings.dart';
import '../../state/settings_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController pinCtrl;
  late TextEditingController etrierCtrl;
  late TextEditingController dieselCtrl;

  @override
  void initState() {
    super.initState();
    final s = context.read<SettingsController>().state;
    pinCtrl = TextEditingController(text: s.pin);
    etrierCtrl = TextEditingController(text: s.etrierStdPrice.toString());
    dieselCtrl = TextEditingController(text: s.dieselFactor.toString());
  }

  @override
  void dispose() {
    pinCtrl.dispose();
    etrierCtrl.dispose();
    dieselCtrl.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final sc = context.read<SettingsController>();
    final newS = sc.state.copyWith(
      pin: pinCtrl.text.trim(),
      etrierStdPrice: double.tryParse(etrierCtrl.text.replaceAll(',', '.')) ?? sc.state.etrierStdPrice,
      dieselFactor: double.tryParse(dieselCtrl.text.replaceAll(',', '.')) ?? sc.state.dieselFactor,
    );
    await sc.update(newS);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Paramètres sauvegardés")));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>().state;

    return Scaffold(
      appBar: AppBar(title: const Text("Paramètres")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: pinCtrl,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: "PIN (vide = désactivé)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: etrierCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: "Prix étrier standard",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: dieselCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: "Facteur gasoil (dans formule transport)",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: save,
            icon: const Icon(Icons.save),
            label: const Text("Enregistrer"),
          ),
          const SizedBox(height: 12),
          Text("Actuel: étrier=${s.etrierStdPrice}, dieselFactor=${s.dieselFactor}"),
        ],
      ),
    );
  }
}