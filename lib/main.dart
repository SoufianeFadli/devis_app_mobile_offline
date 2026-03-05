import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'services/settings_store.dart';
import 'services/storage_service.dart';
import 'state/devis_controller.dart';
import 'state/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settingsStore = SettingsStore();
  final storageService = StorageService();

  final settingsController = SettingsController(settingsStore: settingsStore);
  await settingsController.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsController),
        ChangeNotifierProvider(
          create: (_) => DevisController(storageService: storageService),
        ),
      ],
      child: const DevisOfflineApp(),
    ),
  );
}