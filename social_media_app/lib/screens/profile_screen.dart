import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/colors.dart';

class ProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;
  const ProfileScreen({super.key, this.userData});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> userPosts = [];
  List<Map<String, dynamic>> userFavorites = [];
  List<Map<String, dynamic>> likedPosts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    loadAllData();
  }

  Future<void> loadAllData() async {
    final prefs = await SharedPreferences.getInstance();

    // Load User Posts
    final String? postsString = prefs.getString('posts');
    if (postsString != null) {
      setState(() {
        userPosts = List<Map<String, dynamic>>.from(jsonDecode(postsString));
      });
    }

    // Load Bookmarks/Favorites
    final String? favString = prefs.getString('user_bookmarks');
    if (favString != null) {
      setState(() {
        userFavorites = List<Map<String, dynamic>>.from(jsonDecode(favString));
      });
    }

    // Load Likes (Persistent)
    final String? likesString = prefs.getString('global_likes');
    if (likesString != null) {
      setState(() {
        likedPosts = List<Map<String, dynamic>>.from(jsonDecode(likesString));
      });
    }
  }

  Widget buildImage(dynamic item) {
    var imgSource = item['imageBase64'] ?? item['imageUrl'] ?? item['image'];
    if (imgSource == null) return Container(color: Colors.grey);

    if (imgSource is String) {
      if (imgSource.startsWith('http')) return Image.network(imgSource, fit: BoxFit.cover);
      if (imgSource.startsWith('assets/')) return Image.asset(imgSource, fit: BoxFit.cover);
      try {
        return Image.memory(base64Decode(imgSource), fit: BoxFit.cover);
      } catch (e) {
        return Image.file(File(imgSource), fit: BoxFit.cover);
      }
    }
    return Container(color: Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeige,
      appBar: AppBar(backgroundColor: kTan, title: const Text("Profile")),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const CircleAvatar(radius: 50, backgroundColor: kBrown, child: Icon(Icons.person, size: 50, color: kBeige)),
          const SizedBox(height: 10),
          const Text("Warm Social✨", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          TabBar(
            controller: _tabController,
            labelColor: kBrown,
            indicatorColor: kBrown,
            tabs: const [
              Tab(icon: Icon(Icons.grid_on), text: "Posts"),
              Tab(icon: Icon(Icons.bookmark), text: "Favorites"),
              Tab(icon: Icon(Icons.favorite), text: "Likes"),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                buildGrid(userPosts),
                buildGrid(userFavorites),
                buildGrid(likedPosts), // ✅ Lalabas na dito lahat ng ni-like mo
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildGrid(List<Map<String, dynamic>> items) {
    if (items.isEmpty) return const Center(child: Text("No items yet 🐾"));
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 5, mainAxisSpacing: 5),
      itemBuilder: (context, index) => buildImage(items[index]),
    );
  }
}