import 'package:flutter/material.dart'; // Paket UI Flutter
import 'layar/layar_galeri.dart';       // Halaman galeri utama

void main() {
  runApp(const Tugas1Fharicsyah()); // Inisialisasi aplikasi
}

// Widget utama aplikasi dengan dukungan tema dinamis
class Tugas1Fharicsyah extends StatefulWidget {
  const Tugas1Fharicsyah({super.key});

  @override
  State<Tugas1Fharicsyah> createState() => _Tugas1FharicsyahState();
}

class _Tugas1FharicsyahState extends State<Tugas1Fharicsyah> {
  ThemeMode _mode = ThemeMode.light; // Mode tema saat ini

  // Ganti tema berdasarkan input dari halaman galeri
  void _toggleTheme(bool isDark) {
    setState(() {
      _mode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Galeri Foto Sederhana',
      themeMode: _mode,

      // Tema terang
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF203A43),
          foregroundColor: Colors.white,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF203A43),
        ),
      ),

      // Tema gelap
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1F1F1F),
          foregroundColor: Colors.white,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF2C5364),
        ),
      ),

      home: LayarGaleri(onToggleTheme: _toggleTheme),
      debugShowCheckedModeBanner: false,
    );
  }
}
