import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/plant_model.dart';

class HistoryService {
  static const String _key = 'scan_history';
  static const int _maxHistory = 50;

  Future<List<ScanRecord>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_key) ?? [];
    return jsonList
        .map((json) => ScanRecord.fromJson(jsonDecode(json)))
        .toList()
        .reversed
        .toList();
  }

  Future<void> saveScan(ScanRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_key) ?? [];
    jsonList.add(jsonEncode(record.toJson()));
    if (jsonList.length > _maxHistory) {
      jsonList.removeAt(0);
    }
    await prefs.setStringList(_key, jsonList);
  }

  Future<void> deleteScan(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(_key) ?? [];
    jsonList.removeWhere((json) {
      final map = jsonDecode(json);
      return map['id'] == id;
    });
    await prefs.setStringList(_key, jsonList);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
