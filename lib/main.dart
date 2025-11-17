import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/admin_page.dart';
import 'pages/gudang_page.dart';
import 'pages/kasir_page.dart';
import 'pages/manajer.dart'; // Tambahkan ini untuk halaman manajer
import 'pages/pemilik_page.dart'; // Tambahkan import ini di bagian atas

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sistem Kasir',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        scaffoldBackgroundColor: Colors.grey[50],
        cardTheme: CardTheme(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          margin: const EdgeInsets.symmetric(vertical: 12),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.teal,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.teal,
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      initialRoute: '/home',
      onGenerateRoute: (settings) {
        if (settings.name == '/login') {
          final role = settings.arguments as String?;
          return MaterialPageRoute(
            builder: (context) => LoginPage(role: role ?? ''),
          );
        }
        // Route default
        switch (settings.name) {
          case '/home':
            return MaterialPageRoute(builder: (context) => const HomePage());
          case '/admin':
            return MaterialPageRoute(builder: (context) => const AdminPage());
          case '/kasir':
            return MaterialPageRoute(builder: (context) => const KasirPage());
          case '/gudang':
            return MaterialPageRoute(builder: (context) => const GudangPage());
          case '/manajer':
            return MaterialPageRoute(builder: (context) => const ManajerPage());
          case '/pemilik':
            return MaterialPageRoute(builder: (context) => const PemilikPage());
          default:
            return null;
        }
      },
    );
  }
}
