import 'package:flutter/material.dart';
import '../models/settings.dart';
import '../services/settings_store.dart';

class SettingsController extends ChangeNotifier {
  final SettingsStore settingsStore;
  AppSettings _state = AppSettings.defaults();

  SettingsController({required this.settingsStore});

  AppSettings get state => _state;

  Future<void> load() async {
    _state = await settingsStore.load();
    notifyListeners();
  }

  Future<void> update(AppSettings s) async {
    _state = s;
    await settingsStore.save(s);
    notifyListeners();
  }

  bool get pinEnabled => _state.pin.trim().isNotEmpty;
}