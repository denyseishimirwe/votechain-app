import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'presentation/auth/theme/auth_theme.dart';
import 'presentation/auth/view/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoteChain',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AuthTheme.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AuthTheme.primary,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}
