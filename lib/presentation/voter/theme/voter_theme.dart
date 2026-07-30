import 'package:flutter/material.dart';

/// Visual tokens for the voter module — distinct from admin teal styling.
class VoterTheme {
  static const Color background = Color(0xFFF3F6F4);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF1B5E4B);
  static const Color primarySoft = Color(0xFFD8EDE5);
  static const Color accent = Color(0xFFC45C26);
  static const Color textPrimary = Color(0xFF14201C);
  static const Color textSecondary = Color(0xFF5A6B64);
  static const Color border = Color(0xFFD5E0DB);
  static const Color success = Color(0xFF2E7D4F);
  static const Color danger = Color(0xFFB3261E);

  static const TextStyle pageTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.3,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    height: 1.4,
    color: textSecondary,
  );

  static AppBar appBar({required String title, List<Widget>? actions}) {
    return AppBar(
      backgroundColor: background,
      elevation: 0,
      foregroundColor: textPrimary,
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, color: textPrimary),
      ),
      actions: actions,
    );
  }
}
