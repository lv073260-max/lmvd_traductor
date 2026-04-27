import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const LmvdTraductorApp());
}

class LmvdTraductorApp extends StatelessWidget {
  const LmvdTraductorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LMVD Traductor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1a3a6b)),
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
