import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStore {
  const LocalStore(this.preferences);

  final SharedPreferences preferences;

  List<Map<String, dynamic>> readObjects(String key) {
    final raw = preferences.getString(key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } on FormatException {
      return [];
    }
  }

  Future<void> writeObjects(String key, List<Map<String, dynamic>> values) =>
      preferences.setString(key, jsonEncode(values));
}