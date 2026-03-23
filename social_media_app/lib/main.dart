import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'theme/colors.dart';
import 'screens/splash_screen.dart';
// Ginamit natin ang relative path para iwas error sa package name
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MySocialApp());
}

class MySocialApp extends StatelessWidget {
  const MySocialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Warm Social App',
      theme: ThemeData(
        scaffoldBackgroundColor: kBeige,
        primaryColor: kTan,
        colorScheme: ColorScheme.fromSeed(seedColor: kBrown, primary: kBrown),
        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(color: kBrown),
          focusedBorder:
          UnderlineInputBorder(borderSide: BorderSide(color: kBrown)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kBrown,
            foregroundColor: kBeige,
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const AuthScreen(),
      },
    );
  }
}