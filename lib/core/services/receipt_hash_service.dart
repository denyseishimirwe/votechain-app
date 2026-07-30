import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Shared SHA-256 helper used for vote receipts (reduced-scope stand-in for RSA).
class ReceiptHashService {
  const ReceiptHashService();

  /// Builds a deterministic receipt hash from election, candidate, and voter ids.
  String generate({
    required String electionId,
    required String candidateId,
    required String voterId,
    DateTime? timestamp,
  }) {
    final ts = (timestamp ?? DateTime.now()).toIso8601String();
    final payload = '$electionId|$candidateId|$voterId|$ts';
    final digest = sha256.convert(utf8.encode(payload));
    return digest.toString();
  }
}
