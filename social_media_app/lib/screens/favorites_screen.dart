import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/colors.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Map<String, dynamic>> favorites = [];

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    // Gagamit tayo ng key na 'user_bookmarks' para sa images
    final data = prefs.getString('user_bookmarks');

    if (data != null) {
      final List decoded = jsonDecode(data);
      setState(() {
        favorites = decoded.map<Map<String, dynamic>>((e) => e).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeige,
      appBar: AppBar(
        backgroundColor: kTan,
        title: const Text("FAVORITES", style: TextStyle(color: kBrown)),
        centerTitle: true,
      ),
      body: favorites.isEmpty
          ? const Center(child: Text("No favorites yet"))
          : ListView.builder(
        itemCount: favorites.length,
        itemBuilder: (context, index) {
          final item = favorites[index];
          return Card(
            margin: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (item['imageBase64'] != null)
                  Image.memory(base64Decode(item['imageBase64']), height: 200, width: double.infinity, fit: BoxFit.cover),
                if (item['imageUrl'] != null)
                  Image.network(item['imageUrl'], height: 200, width: double.infinity, fit: BoxFit.cover),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(item["caption"] ?? ""),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}