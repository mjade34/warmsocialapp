import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/colors.dart';

class DogMemesScreen extends StatefulWidget {
  const DogMemesScreen({super.key});

  @override
  State<DogMemesScreen> createState() => _DogScreenState();
}

class _DogScreenState extends State<DogMemesScreen> {
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> dogPosts = [
    {"image": "assets/memes/memes1.jpg", "caption": "Funny meme 1!"},
    {"image": "assets/memes/memes2.jpg", "caption": "Laugh out loud!"},
    {"image": "assets/memes/memes3.jpg", "caption": "So cute!"},
    {"image": "assets/memes/memes4.jpg", "caption": "Doggo vibes"},
    {"image": "assets/memes/memes5.jpg", "caption": "Hilarious pup!"},
  ];

  Set<String> likedMemes = {}; // Track liked memes locally
  Map<String, List<String>> memeComments = {}; // Track comments per meme

  void _scrollMore() {
    _scrollController.animateTo(
      _scrollController.offset + 300,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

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
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final text = _controller.text.trim();
                if (text.isNotEmpty) {
                  setState(() {
                    memeComments.putIfAbsent(imagePath, () => []);
                    memeComments[imagePath]!.add(text);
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
          "Dog Memes Feed 🐾",
          style: TextStyle(color: kBrown),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(12),
        itemCount: dogPosts.length + 1,
        itemBuilder: (context, index) {
          if (index == dogPosts.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: GestureDetector(
                  onTap: _scrollMore,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 20),
                    decoration: BoxDecoration(
                      color: kTan,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: kBrown.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(2, 2),
                        ),
                      ],
                    ),
                    child: const Text(
                      "Scroll for more memes…",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: kBrown,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          final post = dogPosts[index];
          final imagePath = post["image"]!;
          final caption = post["caption"]!;
          final comments = memeComments[imagePath] ?? [];

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _getFavorites(),
            builder: (context, snapshot) {
              bool isFavorited = false;
              if (snapshot.hasData) {
                isFavorited =
                    snapshot.data!.any((e) => e["title"] == imagePath);
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                shadowColor: kBrown.withOpacity(0.2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // USER ROW
                    const ListTile(
                      leading: CircleAvatar(
                        backgroundColor: kBrown,
                        child: Icon(Icons.person, color: kBeige),
                      ),
                      title: Text("User"),
                    ),
                    // IMAGE + FAVORITE BUTTON
                    Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: imagePath.startsWith("http")
                                ? Image.network(
                                    imagePath,
                                    width: double.infinity,
                                    fit: BoxFit.contain,
                                  )
                                : Image.asset(
                                    imagePath,
                                    width: double.infinity,
                                    fit: BoxFit.contain,
                                  ),
                          ),
                        ),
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

                              final memeData = {
                                "type": "meme",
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
                                favs.add(memeData);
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
                    // CAPTION
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: Text(
                        caption,
                        style: const TextStyle(
                          fontSize: 14,
                          color: kBrown,
                        ),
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
                              likedMemes.contains(imagePath)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: likedMemes.contains(imagePath)
                                  ? Colors.red
                                  : kBrown,
                            ),
                            onPressed: () {
                              setState(() {
                                if (likedMemes.contains(imagePath)) {
                                  likedMemes.remove(imagePath);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text("Unliked meme")),
                                  );
                                } else {
                                  likedMemes.add(imagePath);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Liked meme")),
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
                              .map((c) => Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 2),
                                    child: Text(
                                      c,
                                      style: const TextStyle(
                                          fontSize: 13, color: Colors.black87),
                                    ),
                                  ))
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
