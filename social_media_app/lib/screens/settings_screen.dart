import 'package:flutter/material.dart';
import '../theme/colors.dart';
import 'login_screen.dart'; //

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings", style: TextStyle(color: kBrown)),
        backgroundColor: kTan,
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 12),
          settingsItem(
            context,
            Icons.person,
            "Account",
            "Manage your account, change name, email, and password.",
          ),
          settingsItem(
            context,
            Icons.lock,
            "Privacy",
            "Control who sees your posts and profile information.",
          ),
          settingsItem(
            context,
            Icons.notifications,
            "Notifications",
            "Manage notification preferences for posts, messages, and more.",
          ),
          settingsItem(
            context,
            Icons.help,
            "Help & Support",
            "Get help, FAQs, and support for app issues.",
          ),
          settingsItem(
            context,
            Icons.info,
            "About",
            "App version, terms of service, and privacy policy.",
          ),
          settingsItem(
            context,
            Icons.logout,
            "Log Out",
            "Sign out from your account.",
            isLogout: true,
          ),
        ],
      ),
    );
  }

  Widget settingsItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle, {
    bool isLogout = false,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: Icon(icon, color: kBrown),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          if (isLogout) {
            // Log out: bumalik sa AuthScreen
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const AuthScreen()),
              (route) => false, // Remove all previous routes
            );
          } else {
            // Ipakita ang dialog para sa bawat settings item
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(title),
                content: Text(subtitle),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("OK"),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
