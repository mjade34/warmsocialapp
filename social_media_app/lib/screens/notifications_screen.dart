import 'package:flutter/material.dart';
import '../theme/colors.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  final List<Map<String, String>> notifications = const [
    {
      "name": "Renelyn Cruz",
      "profile": "assets/messages/renelyn.jpg",
      "action": "reacted to a photo you posted"
    },
    {
      "name": "Renelyn Cruz",
      "profile": "assets/messages/renelyn.jpg",
      "action": "saved your post"
    },
    {
      "name": "Michaela Pacamana",
      "profile": "assets/messages/michaela.jpg",
      "action": "reacted to a photo you posted"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kTan,
        title: const Text("Notifications", style: TextStyle(color: kBrown)),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notif = notifications[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundImage: AssetImage(notif['profile']!),
              ),
              title: Text(notif['name']!),
              subtitle: Text(notif['action']!),
            ),
          );
        },
      ),
    );
  }
}
