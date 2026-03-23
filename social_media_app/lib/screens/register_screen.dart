import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart'; // IDINAGDAG: Import para sa Firebase
import '../theme/colors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  int step = 1;

  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final birthday = TextEditingController();
  final phone = TextEditingController();
  final username = TextEditingController();
  final password = TextEditingController();
  String gender = "";
  bool agree = false;
  bool _isLoading = false; // IDINAGDAG: Para sa loading state

  @override
  void dispose() {
    firstName.dispose();
    lastName.dispose();
    birthday.dispose();
    phone.dispose();
    username.dispose();
    password.dispose();
    super.dispose();
  }

  void nextStep() {
    if (step == 1) {
      if (firstName.text.trim().isEmpty ||
          lastName.text.trim().isEmpty ||
          birthday.text.trim().isEmpty) {
        _showSnackBar("Please fill up all fields");
        return;
      }
    }

    if (step == 2) {
      if (gender.isEmpty || phone.text.trim().isEmpty) {
        _showSnackBar("Please select gender and enter phone number");
        return;
      }
    }

    setState(() => step++);
  }

  void previousStep() {
    if (step > 1) setState(() => step--);
  }

  void createAccount() async {
    if (username.text.trim().isEmpty || password.text.trim().isEmpty) {
      _showSnackBar("Please enter username and password");
      return;
    }
    if (!agree) {
      _showSnackBar("You must agree to the policies");
      return;
    }

    // IDINAGDAG: Firebase Registration Logic
    setState(() => _isLoading = true);

    try {
      // Ginagawang email format ang username para tanggapin ng Firebase
      String emailFormat = "${username.text.trim()}@warmsocial.com";

      // Ito ang mag-cre-create ng user sa Firebase Console
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailFormat,
        password: password.text.trim(),
      );

      // Save account persistently (Existing logic mo)
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', username.text.trim());
      await prefs.setString('password', password.text.trim());

      if (!mounted) return;
      setState(() => _isLoading = false);

      _showSnackBar("Account created successfully 🐾");
      Navigator.pop(context); // Go back to login

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (e.code == 'weak-password') {
        _showSnackBar("The password provided is too weak.");
      } else if (e.code == 'email-already-in-use') {
        _showSnackBar("This username is already taken.");
      } else {
        _showSnackBar(e.message ?? "Registration failed.");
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
        content: Text(message, style: const TextStyle(color: kBrown)),
      ),
    );
  }

  void _showPoliciesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: kBeige,
        title: const Text('Warm Social Policies',
            style: TextStyle(color: kBrown, fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Community Rules and Policies\n',
                style: TextStyle(fontWeight: FontWeight.bold, color: kBrown),
              ),
              Text(
                '1. Be respectful and kind.\n'
                    '2. No hate speech or harassment.\n'
                    '3. Share content responsibly.\n'
                    '4. Protect privacy and personal data.\n'
                    '5. Follow all applicable laws.\n',
                style: TextStyle(color: kBrown),
              ),
              SizedBox(height: 15),
              Text(
                'By using Warm, you agree to these policies to help keep our community safe, respectful, and welcoming for everyone.',
                style: TextStyle(color: kBrown),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: kBrown)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBeige,
      appBar: AppBar(
        title: Text("Create Account (Step $step of 3)"),
        backgroundColor: kTan,
        foregroundColor: kBrown,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: stepWidget(),
          ),
        ),
      ),
    );
  }

  Widget stepWidget() {
    switch (step) {
      case 1:
        return Column(
          key: const ValueKey(1),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Tell us about yourself",
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: kBrown),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            _buildTextField(firstName, "First Name"),
            const SizedBox(height: 15),
            _buildTextField(lastName, "Last Name"),
            const SizedBox(height: 15),
            _buildTextField(birthday, "Birthday (MM/DD/YY)"),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: kBrown, foregroundColor: kBeige),
              onPressed: nextStep,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text("Next"),
              ),
            ),
          ],
        );

      case 2:
        return Column(
          key: const ValueKey(2),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "A few more details",
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: kBrown),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text("What's your gender?",
                style: TextStyle(color: kBrown, fontSize: 16)),
            RadioListTile<String>(
              activeColor: kBrown,
              title: const Text("Female", style: TextStyle(color: kBrown)),
              value: "Female",
              groupValue: gender,
              onChanged: (value) => setState(() => gender = value!),
            ),
            RadioListTile<String>(
              activeColor: kBrown,
              title: const Text("Male", style: TextStyle(color: kBrown)),
              value: "Male",
              groupValue: gender,
              onChanged: (value) => setState(() => gender = value!),
            ),
            const SizedBox(height: 15),
            _buildTextField(phone, "Phone Number",
                keyboardType: TextInputType.phone),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: kBrown, foregroundColor: kBeige),
              onPressed: nextStep,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text("Next"),
              ),
            ),
            TextButton(
              onPressed: previousStep,
              child: const Text("Back", style: TextStyle(color: kBrown)),
            ),
          ],
        );

      case 3:
      default:
        return Column(
          key: const ValueKey(3),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Secure your account",
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: kBrown),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            _buildTextField(username, "Username"),
            const SizedBox(height: 15),
            _buildTextField(password, "Password", obscureText: true),
            const SizedBox(height: 20),
            CheckboxListTile(
              activeColor: kBrown,
              value: agree,
              title: RichText(
                text: TextSpan(
                  text: 'I agree to ',
                  style: const TextStyle(color: kBrown),
                  children: [
                    TextSpan(
                      text: 'Warm Social Policies',
                      style: const TextStyle(
                          color: Colors.blue,
                          decoration: TextDecoration.underline),
                      recognizer: TapGestureRecognizer()
                        ..onTap = _showPoliciesDialog,
                    ),
                  ],
                ),
              ),
              onChanged: (value) => setState(() => agree = value!),
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 30),
            // Inayos natin ang button para magpakita ng loading spinner
            _isLoading
                ? const Center(child: CircularProgressIndicator(color: kBrown))
                : ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: kBrown, foregroundColor: kBeige),
              onPressed: createAccount,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text("Create Account"),
              ),
            ),
            TextButton(
              onPressed: previousStep,
              child: const Text("Back", style: TextStyle(color: kBrown)),
            ),
          ],
        );
    }
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {bool obscureText = false, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kBrown),
        focusedBorder:
        const OutlineInputBorder(borderSide: BorderSide(color: kBrown)),
        enabledBorder:
        const OutlineInputBorder(borderSide: BorderSide(color: kTan)),
      ),
    );
  }
}