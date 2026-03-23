import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/colors.dart';

class TipsScreen extends StatefulWidget {
  const TipsScreen({super.key});

  @override
  State<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends State<TipsScreen> {
  final ScrollController _scrollController = ScrollController();

  // List of all tips
  final List<Map<String, String>> tips = [
    {
      "title": "How to train a puppy?",
      "content": "1. Start with Potty Training:\n"
          " - Take your puppy outside every 2-3 hours.\n"
          " - Always bring them to the same spot.\n"
          " - Praise or give a treat when they pee or poop outside.\n"
          " - Take them out after waking up, eating, and playing.\n\n"
          "2. Use Positive Reinforcement:\n"
          " - Reward good behavior so the puppy learns faster.\n"
          " - Examples: Give small treats, say 'Good dog!', pet them or play.\n"
          "Avoid yelling or hitting; puppies learn better with rewards.",
    },
    {
      "title": "How often should I bathe my dog?",
      "content":
          "Dogs usually need a bath every 3–4 weeks. However, it depends on their breed, coat type, "
              "and activity level. Too frequent bathing may remove natural oils from their skin.",
    },
    {
      "title": "Dog exercise tips",
      "content": "1. Take your dog for daily walks.\n"
          "2. Play fetch or tug-of-war.\n"
          "3. Use puzzle toys to keep them mentally stimulated.\n"
          "4. Adjust exercise based on breed and age.",
    },
    {
      "title": "Signs your dog is sick",
      "content": " - Loss of appetite\n"
          " - Vomiting or diarrhea\n"
          " - Excessive thirst or urination\n"
          " - Lethargy or unusual behavior\n"
          " - Coughing, sneezing, or breathing issues\n"
          "If these symptoms persist, consult a vet.",
    },
    {
      "title": "How to groom your dog?",
      "content": " - Brush your dog's coat regularly.\n"
          " - Trim nails every few weeks.\n"
          " - Clean ears and eyes as needed.\n"
          " - Use dog-friendly shampoos for bathing.",
    },
    {
      "title": "Healthy diet for dogs",
      "content":
          " - Provide high-quality dog food suitable for your dog's age and size.\n"
              " - Include fresh water at all times.\n"
              " - Avoid feeding chocolate, grapes, onions, and human junk food.",
    },
    {
      "title": "Preventing fleas and ticks",
      "content": " - Use vet-recommended flea and tick treatments.\n"
          " - Check your dog's coat regularly.\n"
          " - Keep your home and yard clean.",
    },
    {
      "title": "Traveling with your dog",
      "content": " - Use a secure crate or seatbelt harness.\n"
          " - Bring water, food, and comfort items.\n"
          " - Take breaks on long trips to let your dog stretch and relieve itself.",
    },
    {
      "title": "Socializing your dog",
      "content":
          " - Introduce your dog to new people, pets, and environments.\n"
              " - Use treats and positive reinforcement.\n"
              " - Start gradually and safely to avoid fear or aggression.",
    },
    {
      "title": "Dental care for dogs",
      "content":
          " - Brush your dog's teeth regularly with dog-friendly toothpaste.\n"
              " - Provide dental chews and toys.\n"
              " - Schedule regular vet checkups for oral health.",
    },
  ];

  int currentIndex = 0;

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

  @override
  Widget build(BuildContext context) {
    final currentTip = tips[currentIndex];

    return Scaffold(
      backgroundColor: kBeige,
      appBar: AppBar(
        backgroundColor: kTan,
        title: const Text(
          "Dog Care Tips 🐾",
          style: TextStyle(color: kBrown),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _getFavorites(),
        builder: (context, snapshot) {
          bool isFavorited = false;
          if (snapshot.hasData) {
            isFavorited =
                snapshot.data!.any((e) => e["title"] == currentTip["title"]);
          }

          return Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  shadowColor: kBrown.withOpacity(0.2),
                  child: ExpansionTile(
                    iconColor: kBrown,
                    collapsedIconColor: kBrown,
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            currentTip["title"]!,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: kBrown,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            isFavorited
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            color: Colors.amber,
                          ),
                          onPressed: () async {
                            List<Map<String, dynamic>> favs =
                                await _getFavorites();

                            final tipData = {
                              "type": "tip",
                              "title": currentTip["title"],
                              "content": currentTip["content"],
                            };

                            bool exists = favs
                                .any((e) => e["title"] == currentTip["title"]);

                            if (exists) {
                              favs.removeWhere(
                                  (e) => e["title"] == currentTip["title"]);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Removed from favorites")),
                              );
                            } else {
                              favs.add(tipData);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("Added to favorites")),
                              );
                            }

                            await _saveFavorites(favs);
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          currentTip["content"]!,
                          style: const TextStyle(fontSize: 15, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kBrown),
                      onPressed: () {
                        if (currentIndex == 0) {
                          Navigator.pop(context); // Back to Tips home
                        } else {
                          setState(() {
                            currentIndex--;
                          });
                        }
                      },
                      child: const Text("Back"),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kBrown),
                      onPressed: () {
                        if (currentIndex < tips.length - 1) {
                          setState(() {
                            currentIndex++;
                          });
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("No more tips")),
                          );
                        }
                      },
                      child: const Text("Next"),
                    ),
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
