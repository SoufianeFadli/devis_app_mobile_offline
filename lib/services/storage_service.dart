import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/devis_result.dart';

class StorageService {
  static const _fileName = "devis_history_v1.json";

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File("${dir.path}/$_fileName");
  }

  Future<List<DevisResult>> loadAll() async {
    final f = await _file();
    if (!await f.exists()) return [];
    final raw = await f.readAsString();
    if (raw.trim().isEmpty) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map(DevisResult.fromJson).toList().reversed.toList();
  }

  Future<void> save(DevisResult devis) async {
    final all = await loadAll();
    final merged = [devis, ...all];
    final f = await _file();
    await f.writeAsString(jsonEncode(merged.map((e) => e.toJson()).toList()));
  }

  Future<void> clear() async {
    final f = await _file();
    if (await f.exists()) await f.delete();
  }
}