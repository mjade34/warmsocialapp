import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

Future<List<Map<String, dynamic>>> getFavorites() async {
  final prefs = await SharedPreferences.getInstance();
  final data = prefs.getString('favorites');

  if (data != null) {
    final List decoded = jsonDecode(data);
    return decoded.map<Map<String, dynamic>>((e) => e).toList();
  }
  return [];
}

Future<void> saveFavorites(List<Map<String, dynamic>> favs) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('favorites', jsonEncode(favs));
}
