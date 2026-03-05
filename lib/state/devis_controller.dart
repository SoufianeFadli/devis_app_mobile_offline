import 'package:flutter/material.dart';
import '../models/devis_result.dart';
import '../services/storage_service.dart';

class DevisController extends ChangeNotifier {
  final StorageService storageService;

  DevisController({required this.storageService});

  DevisResult? _current;
  List<DevisResult> _history = [];

  DevisResult? get current => _current;
  List<DevisResult> get history => _history;

  void setCurrent(DevisResult d) {
    _current = d;
    notifyListeners();
  }

  Future<void> loadHistory() async {
    _history = await storageService.loadAll();
    notifyListeners();
  }

  Future<void> saveToHistory(DevisResult d) async {
    await storageService.save(d);
    await loadHistory();
  }

  Future<void> clearHistory() async {
    await storageService.clear();
    await loadHistory();
  }
}