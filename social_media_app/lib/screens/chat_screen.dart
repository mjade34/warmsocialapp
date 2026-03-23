import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/colors.dart';

class ChatScreen extends StatefulWidget {
  final String friendName;
  final String friendProfile;

  const ChatScreen({
    super.key,
    required this.friendName,
    required this.friendProfile,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List<Map<String, dynamic>> messages = [
    {"sender": "friend", "text": "Hello! 👋"},
    {"sender": "me", "text": "Hi, how are you?"},
    {"sender": "friend", "text": "I'm okay, how about you?"},
  ];

  TextEditingController messageController = TextEditingController();
  XFile? selectedImage;

  /// ================= SEND MESSAGE =================
  void sendMessage() {
    if (messageController.text.isEmpty && selectedImage == null) return;

    setState(() {
      messages.add({
        "sender": "me",
        "text": messageController.text,
        "image": selectedImage,
      });
      messageController.clear();
      selectedImage = null;
    });
  }

  /// ================= PICK IMAGE =================
  Future<void> pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        selectedImage = image;
      });
    }
  }

  /// ================= SETTINGS =================
  void _showSettings() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text("Delete Messages"),
              onTap: () {
                setState(() {
                  messages.clear();
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.search, color: kBrown),
              title: const Text("Search in Conversation"),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Search clicked")));
              },
            ),
            ListTile(
              leading: const Icon(Icons.block, color: Colors.red),
              title: const Text("Block"),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text("Blocked!")));
              },
            ),
          ],
        ),
      ),
    );
  }

  /// ================= CHAT BUBBLE =================
  Widget chatBubble(Map<String, dynamic> msg) {
    bool isMe = msg["sender"] == "me";
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe ? kBrown : kTan,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(isMe ? 12 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg["text"] != null && msg["text"].isNotEmpty)
              Text(
                msg["text"],
                style: TextStyle(color: isMe ? kBeige : kBrown),
              ),
            if (msg["image"] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Image.file(
                  File((msg["image"] as XFile).path),
                  height: 150,
                  width: 150,
                  fit: BoxFit.cover,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kTan,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: AssetImage(widget.friendProfile),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(widget.friendName,
                  style: const TextStyle(color: kBrown)),
            ),
            IconButton(
              icon: const Icon(Icons.call, color: kBrown),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Call clicked")));
              },
            ),
            IconButton(
              icon: const Icon(Icons.videocam, color: kBrown),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Video Call clicked")));
              },
            ),
            IconButton(
              icon: const Icon(Icons.settings, color: kBrown),
              onPressed: _showSettings,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          /// ================= MESSAGE LIST =================
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return chatBubble(messages[index]);
              },
            ),
          ),

          /// ================= INPUT BAR =================
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            color: kWhite,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.camera_alt, color: kBrown),
                  onPressed: () => pickImage(ImageSource.camera),
                ),
                IconButton(
                  icon: const Icon(Icons.photo, color: kBrown),
                  onPressed: () => pickImage(ImageSource.gallery),
                ),
                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: kBrown),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
