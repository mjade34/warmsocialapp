import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart'; // IDINAGDAG
import '../theme/colors.dart';
import 'home_screen.dart';
import 'register_screen.dart';


class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {

    if (_username.text.trim().isEmpty || _password.text.trim().isEmpty) {
      _showSnackBar("Please fill in all fields.");
      return;
    }

    setState(() => _isLoading = true);

    // IDINAGDAG: Firebase Authentication Login Logic
    try {
      // Ginagawang email format ang username para sa Firebase
      String email = "${_username.text.trim()}@warmsocial.com";

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: _password.text.trim(),
      );

      // Kung successful ang Firebase login, itutuloy ang SharedPreferences logic mo
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', _username.text.trim());
      await prefs.setString('password', _password.text.trim());

      if (!mounted) return;
      setState(() => _isLoading = false);

      _showSnackBar("Login Successfully");

      Future.delayed(const Duration(seconds: 1), () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      });

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      // Iba't ibang error messages base sa response ng Firebase
      if (e.code == 'user-not-found') {
        _showSnackBar("No user found for that username.");
      } else if (e.code == 'wrong-password') {
        _showSnackBar("Wrong password provided.");
      } else {
        _showSnackBar("Login failed: ${e.message}");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnackBar("An error occurred. Please try again.");
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: kTan,
        content: Text(
          message,
          style: const TextStyle(color: kBrown),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeige,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              const Icon(Icons.pets, size: 80, color: kBrown),

              const SizedBox(height: 20),

              const Text(
                "Warm Social",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: kBrown,
                ),
              ),

              const SizedBox(height: 40),

              _buildTextField(_username, "Username"),

              const SizedBox(height: 15),

              _buildTextField(_password, "Password", obscureText: true),

              const SizedBox(height: 30),

              _isLoading
                  ? const Center(
                  child: CircularProgressIndicator(color: kBrown))
                  : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBrown,
                  foregroundColor: kBeige,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: _submit,
                child: const Text("Login"),
              ),

              const SizedBox(height: 10),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RegisterScreen(),
                    ),
                  );
                },
                child: const Text(
                  "Don't have an account? Register",
                  style: TextStyle(color: kBrown),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String label, {
        bool obscureText = false,
      }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      textInputAction:
      obscureText ? TextInputAction.done : TextInputAction.next,
      onSubmitted: (value) {
        if (obscureText) {
          _submit();
        }
      },
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kBrown),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kBrown),
        ),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: kTan),
        ),
      ),
    );
  }
}