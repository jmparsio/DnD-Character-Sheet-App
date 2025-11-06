import 'package:final_project/firebase_options.dart';
import 'package:final_project/screens/loading_screen.dart';
import 'package:final_project/screens/login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart' as dotenv;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final colorScheme = ColorScheme.fromSeed(
  brightness: Brightness.dark,
  seedColor: const Color.fromARGB(255, 141, 2, 216),
);

final theme = ThemeData(
  useMaterial3: true,
  colorScheme: colorScheme,
  textTheme: GoogleFonts.latoTextTheme().apply(
    bodyColor: colorScheme.onSurface,
    displayColor: colorScheme.onSurface,
  ),
  cardTheme: CardTheme(
    color: colorScheme.surfaceBright,
    elevation: 5,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(15),
    ),
  ),
  appBarTheme: const AppBarTheme().copyWith(
    backgroundColor: colorScheme.surfaceContainerHigh,
  ),
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load environment variables from .env before initializing Firebase
  await dotenv.load(fileName: '.env');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    ProviderScope(
      child: MaterialApp(
        theme: theme,
        home: FirebaseAuth.instance.currentUser == null
            ? const LoginScreen()
            : const LoadingScreen(),
      ),
    ),
  );
}


// TODO 1. add character images