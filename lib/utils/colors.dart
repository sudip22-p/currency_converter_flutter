import 'package:flutter/material.dart';

class AppColors {
  static const List<Color> primaryColors = [
    Color(0xFF575AFF),
    Colors.blue,
    Colors.red,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
  ];
  static const Color blackText = Color(0xFF334155); //#0F172A
  static const Color whiteText = Color(0xFFE4F5F9);
  //for light mode
  static const Color lightModeIconBcg = Color(0xFFE2E8F0);
  static const Color lightInputField = Color(0xFF212121);
  static const Color lightBcgFirst = Color(0xFFFFFFFF);
  static const Color lightBcgSecond = Color(0xFFF8FAFC);
  static const Color lightIconColor = Color.fromARGB(255, 167, 185, 209);
  //for dark mode
  static const Color darkModeIconBcg = Color(0xFF475569);
  static const Color darkInputField = Color(0xFF334155);
  static const Color darkBcgFirst = Color(0xFF0F172A);
  static const Color darkBcgSecond = Color(0xFF1E293B);
  static const Color darkIconColor = Color(0xFFF4A011);
  // for popups, and errors ...
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color errorColor = Color(0xFFF44336);
}
