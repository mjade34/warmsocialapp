import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/colors.dart';
import 'all_dogs_screen.dart';
import 'tips_screen.dart';
import 'dog_memes_screen.dart';
import 'profile_screen.dart';
import 'messages_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

// Global variable para sa session likes
List<Map<String, dynamic>> globalLikes = [];

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedTab = "Home";
  List<Map<String, dynamic>> posts = [];
  XFile? selectedImage;
  TextEditingController captionController = TextEditingController();

  final List<Map<String, String>> registeredUsers = [
    {"name": "Juan Dela Cruz", "username": "juan_doglover", "profilePic": "https://i.pravatar.cc/150?u=juan"},
    {"name": "Maria Clara", "username": "maria_paws", "profilePic": "https://i.pravatar.cc/150?u=maria"},
    {"name": "Gemini Dog", "username": "gemini_puppy", "profilePic": "https://i.pravatar.cc/150?u=gemini"},
  ];

  @override
  void initState() {
    super.initState();
    loadPosts();
    loadGlobalLikes();
    addSamplePosts();
  }

  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => selectedImage = image);
      showMessage("Image selected! 📸");
    }
  }

  void handleLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void addSamplePosts() {
    if (posts.isEmpty) {
      final samplePosts = [
        {
          "author": "Juan Dela Cruz",
          "authorImage": "https://i.pravatar.cc/150?u=juan",
          "caption": "Golden retriever 🐕",
          "imageUrl": "https://images.unsplash.com/photo-1558788353-f76d92427f16",
          "likes": 0,
        },
        {
          "author": "Maria Clara",
          "authorImage": "https://i.pravatar.cc/150?u=maria",
          "caption": "Dog meme 😂",
          "imageUrl": "https://images.unsplash.com/photo-1537151625747-768eb6cf92b2",
          "likes": 0,
        },
      ];
      posts.addAll(samplePosts);
    }
  }

  Future<void> loadPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? postsString = prefs.getString('posts');
    if (postsString != null) {
      setState(() {
        posts = List<Map<String, dynamic>>.from(jsonDecode(postsString));
      });
    }
  }

  Future<void> loadGlobalLikes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? likesString = prefs.getString('global_likes');
    if (likesString != null) {
      setState(() {
        globalLikes = List<Map<String, dynamic>>.from(jsonDecode(likesString));
      });
    }
  }

  Future<void> savePosts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('posts', jsonEncode(posts));
  }

  void createPost() async {
    if (selectedImage == null && captionController.text.isEmpty) {
      showMessage("Add image or caption first");
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    String currentUserName = prefs.getString('username') ?? "Me";

    String? base64Image;
    if (selectedImage != null) {
      final bytes = await selectedImage!.readAsBytes();
      base64Image = base64Encode(bytes);
    }

    setState(() {
      posts.insert(0, {
        "author": currentUserName,
        "authorImage": null,
        "imageBase64": base64Image,
        "caption": captionController.text,
        "likes": 0,
      });
      selectedImage = null;
      captionController.clear();
    });
    savePosts();
    showMessage("Post created 🐶");
  }

  void handleLike(Map<String, dynamic> post) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      bool isLiked = globalLikes.any((item) => item['caption'] == post['caption']);

      if (isLiked) {
        post["likes"] = (post["likes"] ?? 0) > 0 ? (post["likes"] - 1) : 0;
        globalLikes.removeWhere((item) => item['caption'] == post['caption']);
      } else {
        post["likes"] = (post["likes"] ?? 0) + 1;
        globalLikes.add(post);
      }
    });
    await prefs.setString('global_likes', jsonEncode(globalLikes));
    savePosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeige,
      appBar: AppBar(
        backgroundColor: kTan,
        title: const Text("WarmSocial 🐶", style: TextStyle(color: kBrown)),
        centerTitle: true,
        actions: [
          IconButton(onPressed: handleLogout, icon: const Icon(Icons.logout, color: Colors.red)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          // Post Input Area
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                child: const CircleAvatar(backgroundColor: kBrown, child: Icon(Icons.person, color: kBeige)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: captionController,
                  decoration: const InputDecoration(hintText: "Share a paw-some moment...", border: OutlineInputBorder()),
                ),
              ),
              IconButton(icon: const Icon(Icons.camera_alt, color: kBrown), onPressed: pickImage),
              ElevatedButton(onPressed: createPost, style: ElevatedButton.styleFrom(backgroundColor: kBrown), child: const Text("Post", style: TextStyle(color: kBeige))),
            ],
          ),
          const SizedBox(height: 16),

          // ✅ IBINALIK: Categories Buttons Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                categoryButton("Home", () {}),
                categoryButton("All Dogs", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AllDogsScreen()))),
                categoryButton("Tips", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TipsScreen()))),
                categoryButton("Dog Memes", () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DogMemesScreen()))),
                IconButton(
                    icon: const Icon(Icons.message, color: kBrown),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen()))),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Feed Section
          ...posts.map((post) {
            bool isLiked = globalLikes.any((item) => item['caption'] == post['caption']);

            return Card(
              color: kWhite,
              margin: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: kBrown,
                      backgroundImage: post["authorImage"] != null ? NetworkImage(post["authorImage"]) : null,
                      child: post["authorImage"] == null ? const Icon(Icons.person, color: kBeige) : null,
                    ),
                    title: Text(post["author"] ?? "Anonymous", style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),

                  if (post["imageUrl"] != null)
                    Image.network(post["imageUrl"], height: 250, width: double.infinity, fit: BoxFit.contain)
                  else if (post["imageBase64"] != null)
                    Image.memory(base64Decode(post["imageBase64"]), height: 250, width: double.infinity, fit: BoxFit.contain),

                  Padding(padding: const EdgeInsets.all(12), child: Text(post["caption"] ?? "")),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Row(children: [
                        IconButton(icon: Icon(Icons.favorite, color: isLiked ? Colors.red : Colors.grey), onPressed: () => handleLike(post)),
                        Text("${post["likes"] ?? 0}"),
                      ]),
                      const Icon(Icons.comment, color: Colors.grey),
                      const Icon(Icons.share, color: Colors.grey),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // ✅ Helper widget para sa category buttons
  Widget categoryButton(String text, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: kBrown, foregroundColor: kBeige),
          onPressed: onTap,
          child: Text(text)),
    );
  }
}