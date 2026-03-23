import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/colors.dart';

class AllDogsScreen extends StatefulWidget {
  const AllDogsScreen({super.key});

  @override
  State<AllDogsScreen> createState() => _AllDogsScreenState();
}

class _AllDogsScreenState extends State<AllDogsScreen> {
  Set<String> likedDogs = {}; // track liked dogs locally
  Map<String, List<String>> dogComments = {}; // track comments per image

  List<Map<String, String>> dogs = [
    {
      "name": "Husky",
      "image": "assets/alldogs/husky.jpg",
      "caption": "Energetic and playful!"
    },
    {
      "name": "Golden Retriever",
      "image": "assets/alldogs/golden_retriever.jpg",
      "caption": "Friendly and loyal companion."
    },
    {
      "name": "Pomeranian",
      "image": "assets/alldogs/pomeranian.jpg",
      "caption": "Small but full of personality!"
    },
    {
      "name": "Shih Tzu",
      "image": "assets/alldogs/shihtzu.jpg",
      "caption": "Adorable and cuddly lap dog."
    },
    {
      "name": "Bulldog",
      "image": "assets/alldogs/bulldog.jpg",
      "caption": "Calm and strong."
    },
    {
      "name": "Labrador Retriever",
      "image": "assets/alldogs/labrador_retriever.jpg",
      "caption": "Great family dog."
    },
    {
      "name": "German Shepherd",
      "image": "assets/alldogs/german_shepherd.jpg",
      "caption": "Intelligent and protective."
    },
    {
      "name": "Chihuahua",
      "image": "assets/alldogs/chihuahua.jpg",
      "caption": "Tiny but fierce!"
    },
    {
      "name": "Aspin",
      "image": "assets/alldogs/aspin.jpg",
      "caption": "Loyal Filipino companion."
    },
  ];

  /// SharedPreferences helpers for favorites
  Future<List<Map<String, dynamic>>> _getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('favorites');
    if (data != null) {
      final List decoded = jsonDecode(data);
      return decoded.map<Map<String, dynamic>>((e) => e).toList();
    }
    return [];
  }

  Future<void> _saveFavorites(List<Map<String, dynamic>> favs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('favorites', jsonEncode(favs));
  }

  void _showCommentDialog(String imagePath) {
    final TextEditingController _controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Write a comment"),
          content: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: "Type your comment here",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final text = _controller.text.trim();
                if (text.isNotEmpty) {
                  setState(() {
                    if (!dogComments.containsKey(imagePath)) {
                      dogComments[imagePath] = [];
                    }
                    dogComments[imagePath]!.add(text);
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Comment added")),
                  );
                }
              },
              child: const Text("Post"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeige,
      appBar: AppBar(
        backgroundColor: kTan,
        title: const Text(
          "All Dogs 🐶",
          style: TextStyle(color: kBrown),
        ),
      ),
      body: ListView.builder(
        itemCount: dogs.length,
        itemBuilder: (context, index) {
          final dog = dogs[index];
          final imagePath = dog["image"]!;
          final dogName = dog["name"]!;
          final caption = dog["caption"]!;
          final comments = dogComments[imagePath] ?? [];

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _getFavorites(),
            builder: (context, snapshot) {
              bool isFavorited = false;
              if (snapshot.hasData) {
                isFavorited =
                    snapshot.data!.any((e) => e["title"] == imagePath);
              }

              return Card(
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                shadowColor: kBrown.withOpacity(0.2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // USER INFO ROW
                    const ListTile(
                      leading: CircleAvatar(
                        backgroundColor: kBrown,
                        child: Icon(Icons.person, color: kBeige),
                      ),
                      title: Text("User"),
                    ),
                    Stack(
                      children: [
                        Image.asset(
                          imagePath,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                        // FAVORITE BUTTON
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            icon: Icon(
                              isFavorited
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              color: Colors.amber,
                            ),
                            onPressed: () async {
                              List<Map<String, dynamic>> favs =
                                  await _getFavorites();

                              final dogData = {
                                "type": "dog",
                                "title": imagePath,
                                "caption": caption,
                              };

                              bool exists =
                                  favs.any((e) => e["title"] == imagePath);

                              if (exists) {
                                favs.removeWhere(
                                    (e) => e["title"] == imagePath);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text("Removed from favorites")),
                                );
                              } else {
                                favs.add(dogData);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text("Added to favorites")),
                                );
                              }

                              await _saveFavorites(favs);
                              setState(() {});
                            },
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dogName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: kBrown,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            caption,
                            style: const TextStyle(
                              fontSize: 14,
                              color: kBrown,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // LIKE, COMMENT, SHARE BUTTONS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(
                              likedDogs.contains(imagePath)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: likedDogs.contains(imagePath)
                                  ? Colors.red
                                  : kBrown,
                            ),
                            onPressed: () {
                              setState(() {
                                if (likedDogs.contains(imagePath)) {
                                  likedDogs.remove(imagePath);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text("Unliked dog post")),
                                  );
                                } else {
                                  likedDogs.add(imagePath);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text("Liked dog post")),
                                  );
                                }
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.comment_outlined,
                                color: kBrown),
                            onPressed: () {
                              _showCommentDialog(imagePath);
                            },
                          ),
                          // UPDATED SHARE BUTTON
                          IconButton(
                            icon: const Icon(Icons.share, color: kBrown),
                            onPressed: () {
                              final TextEditingController _shareController =
                                  TextEditingController();
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title:
                                        const Text("Say something about this"),
                                    content: TextField(
                                      controller: _shareController,
                                      decoration: const InputDecoration(
                                        hintText: "Write a message...",
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context),
                                        child: const Text("Cancel"),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "Shared: ${_shareController.text.trim().isEmpty ? 'No message' : _shareController.text.trim()}",
                                              ),
                                            ),
                                          );
                                        },
                                        child: const Text("Share Now"),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    // DISPLAY COMMENTS
                    if (comments.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: comments
                              .map(
                                (c) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  child: Text(
                                    c,
                                    style: const TextStyle(
                                        fontSize: 13, color: Colors.black87),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
