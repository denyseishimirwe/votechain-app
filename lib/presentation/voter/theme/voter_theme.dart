import 'package:flutter/material.dart';

/// Dark Figma-aligned tokens for the voter module.
class VoterTheme {
  static const Color background = Color(0xFF0A0E17);
  static const Color surface = Color(0xFF131A2B);
  static const Color surfaceAlt = Color(0xFF0F1524);
  static const Color border = Color(0xFF212B41);
  static const Color primary = Color(0xFF2F7FFF);
  static const Color primarySoft = Color(0x1A2F7FFF);
  static const Color textPrimary = Color(0xFFF3F5F9);
  static const Color textSecondary = Color(0xFF8A93A8);
  static const Color textMuted = Color(0xFF5B6478);
  static const Color success = Color(0xFF22C55E);
  static const Color danger = Color(0xFFEF4444);
  static const Color accent = Color(0xFFF59E0B);

  static const double cardRadius = 16;

  static const TextStyle pageTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.2,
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

  static const TextStyle muted = TextStyle(fontSize: 12, color: textMuted);

  static AppBar appBar({required String title, List<Widget>? actions}) {
    return AppBar(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      foregroundColor: textPrimary,
      iconTheme: const IconThemeData(color: textPrimary),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, color: textPrimary),
      ),
      actions: actions,
    );
  }
}
