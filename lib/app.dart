import 'package:flutter/material.dart';

import 'core/constants.dart';
import 'screens/home/home_page.dart';
import 'screens/devis/devis_form_page.dart';
import 'screens/devis/devis_preview_page.dart';
import 'screens/settings/pin_gate_page.dart';
import 'screens/settings/settings_page.dart';

class DevisOfflineApp extends StatelessWidget {
  const DevisOfflineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Devis Mobile Offline',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.seed,
      ),
      initialRoute: Routes.home,
      routes: {
        Routes.home: (_) => const HomePage(),
        Routes.devisForm: (_) => const DevisFormPage(),
        Routes.devisPreview: (_) => const DevisPreviewPage(),
        Routes.pinGate: (_) => PinGatePage(onUnlocked: () {}),
        Routes.settings: (_) => const SettingsPage(),
      },
    );
  }
}