import 'package:flutter/foundation.dart' show kIsWeb;

class AppConstants {
  // API Configuration
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api';
    } else {
      // For Android emulator
      return 'http://10.0.2.2:3000/api';
    }
  }

  // User Categories
  static const List<String> userCategories = [
    'Mahasiswa',
    'Dosen',
    'Staff',
  ];

  // App Colors
  static const int primaryColor = 0xFF6366F1; // Indigo
  static const int accentColor = 0xFF10B981; // Green
  static const int errorColor = 0xFFEF4444; // Red
  static const int warningColor = 0xFFF59E0B; // Amber

  // App Info
  static const String appName = 'E-Voting';
  static const String appVersion = '1.0.0';
  static const String appDescription = 
      'Aplikasi E-Voting adalah platform pemungutan suara elektronik yang aman, '
      'transparan, dan mudah digunakan. Aplikasi ini dirancang untuk memfasilitasi '
      'proses voting digital dengan sistem one user one vote.';
  
  static const String appPurpose = 
      'Memudahkan proses pemungutan suara secara digital dengan menjamin keamanan, '
      'transparansi, dan akurasi hasil voting.';
  
  static const List<String> technologies = [
    'Flutter - Frontend Mobile',
    'Node.js & Express - Backend API',
    'MySQL - Database',
    'JWT - Authentication & Security',
  ];

  static const String teamInfo = 
      'Dikembangkan sebagai Tugas Besar mata kuliah Pemrograman Mobile Flutter.';
}
