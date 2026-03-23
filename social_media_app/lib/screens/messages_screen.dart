import 'package:flutter/material.dart';
import 'chat_screen.dart';
import '../theme/colors.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  final List<Map<String, String>> friends = const [
    {
      'name': 'Rocel Anne Tagudar',
      'profile': 'assets/messages/rocel.jpg',
    },
    {
      'name': 'Renelyn Cruz',
      'profile': 'assets/messages/renelyn.jpg',
    },
    {
      'name': 'Michaela Pacamana',
      'profile': 'assets/messages/michaela.jpg',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kTan,
        title: const Text("Messages", style: TextStyle(color: kBrown)),
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: friends.length,
        itemBuilder: (context, index) {
          final friend = friends[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: AssetImage(friend['profile']!),
            ),
            title: Text(friend['name']!),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    friendName: friend['name']!,
                    friendProfile: friend['profile']!,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
