import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/settings_controller.dart';
import '../../core/constants.dart';

class PinGatePage extends StatefulWidget {
  final VoidCallback onUnlocked;
  const PinGatePage({super.key, required this.onUnlocked});

  @override
  State<PinGatePage> createState() => _PinGatePageState();
}

class _PinGatePageState extends State<PinGatePage> {
  final ctrl = TextEditingController();
  String? err;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  void check() {
    final settings = context.read<SettingsController>();
    if (ctrl.text.trim() == settings.state.pin.trim()) {
      Navigator.pushReplacementNamed(context, Routes.settings);
    } else {
      setState(() => err = "PIN incorrect");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("PIN")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: ctrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Entrer PIN", border: OutlineInputBorder()),
              onSubmitted: (_) => check(),
            ),
            const SizedBox(height: 10),
            FilledButton(onPressed: check, child: const Text("Valider")),
            if (err != null) ...[
              const SizedBox(height: 10),
              Text(err!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
    );
  }
}