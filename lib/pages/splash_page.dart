import 'package:flutter/material.dart';
import 'dart:async';
import 'login_page.dart';
// import 'home_page.dart'; // Simpan jika nanti dibutuhkan

class SplashPage extends StatefulWidget {
  const SplashPage({Key? key}) : super(key: key);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Berpindah ke LoginPage setelah 3 detik
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            // Pastikan file ini ada di folder assets/images/ dan terdaftar di pubspec.yaml
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          color: Colors.black.withOpacity(0.6),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.coffee,
                  size: 100,
                  color: Color(0xFFC9A66B),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Séraya',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Kelola Cafe dengan Séraya',
                  style: TextStyle(
                    fontSize: 18,
                    color: Color(0xFFC9A66B),
                  ),
                ),
                const SizedBox(height: 32),
                // Loading Dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLoadingDot(0),
                    const SizedBox(width: 8),
                    _buildLoadingDot(1),
                    const SizedBox(width: 8),
                    _buildLoadingDot(2),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingDot(int index) {
    return TweenAnimationBuilder<double>(
      // Menggunakan delay berdasarkan index agar muncul bergantian
      duration: Duration(milliseconds: 400 + (index * 200)),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Color(0xFFC9A66B),
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}