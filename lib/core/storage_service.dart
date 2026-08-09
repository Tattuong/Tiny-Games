import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService instance = StorageService._();
  StorageService._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveData(String key, Map<String, dynamic> data) async {
    await _prefs.setString(key, jsonEncode(data));
  }

  Future<Map<String, dynamic>?> getData(String key) async {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> saveString(String key, String value) => _prefs.setString(key, value);
  Future<String?> getString(String key) async => _prefs.getString(key);
  Future<void> saveBool(String key, bool value) => _prefs.setBool(key, value);
  Future<bool?> getBool(String key) async => _prefs.getBool(key);
  Future<void> saveInt(String key, int value) => _prefs.setInt(key, value);
  Future<int?> getInt(String key) async => _prefs.getInt(key);
  Future<void> saveStringList(String key, List<String> value) => _prefs.setStringList(key, value);
  Future<List<String>?> getStringList(String key) async => _prefs.getStringList(key);
}
