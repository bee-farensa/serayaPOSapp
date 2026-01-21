// main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Tambahkan ini
import 'firebase_options.dart'; // Tambahkan ini
import 'pages/login_page.dart';
// import 'pages/splash_page.dart';
// import 'pages/grafik_penjualan.dart';

void main() async {
  // Wajib ditambahkan agar Flutter bisa menjalankan plugin sebelum runApp
  WidgetsFlutterBinding.ensureInitialized();

  // Memulai koneksi ke Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CafePOSApp());
}

class CafePOSApp extends StatelessWidget {
  const CafePOSApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kasir Cafe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF121212),
        brightness: Brightness.dark,
        // Tips: Tambahkan primarySwatch brown agar lebih terasa tema kafenya
        primarySwatch: Colors.brown,
      ),
      // home: const GrafikMingguan(),
      home: const LoginPage(),
    );
  }
}
