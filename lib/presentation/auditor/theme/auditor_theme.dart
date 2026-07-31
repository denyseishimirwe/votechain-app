import 'package:flutter/material.dart';

/// VoteChain dark palette shared by Auditor screens (matches Admin / Figma).
class AuditorTheme {
  static const Color background = Color(0xFF0A0E17);
  static const Color surface = Color(0xFF131A2B);
  static const Color surfaceAlt = Color(0xFF0F1524);
  static const Color surfaceBorder = Color(0xFF212B41);
  static const Color primary = Color(0xFF2F7FFF);
  static const Color textPrimary = Color(0xFFF3F5F9);
  static const Color textSecondary = Color(0xFF8A93A8);
  static const Color textMuted = Color(0xFF5B6478);
  static const Color hashChip = Color(0xFF1A2744);

  static const TextStyle pageTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.2,
  );

  static const TextStyle pageSubtitle = TextStyle(
    fontSize: 14,
    color: textSecondary,
    height: 1.45,
  );

  static const TextStyle cardTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle label = TextStyle(
    fontSize: 11,
    letterSpacing: 0.8,
    fontWeight: FontWeight.w600,
    color: textSecondary,
  );

  static const TextStyle body = TextStyle(fontSize: 14, color: textPrimary);

  static const TextStyle muted = TextStyle(fontSize: 13, color: textSecondary);
}
