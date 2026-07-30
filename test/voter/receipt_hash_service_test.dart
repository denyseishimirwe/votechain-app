import 'package:flutter_test/flutter_test.dart';
import 'package:votechain/core/services/receipt_hash_service.dart';

void main() {
  group('ReceiptHashService', () {
    const service = ReceiptHashService();

    test('generates a stable SHA-256 hex digest for the same inputs', () {
      final ts = DateTime.utc(2026, 7, 29, 12, 0, 0);
      final first = service.generate(
        electionId: 'election-1',
        candidateId: 'candidate-a',
        voterId: 'voter-1',
        timestamp: ts,
      );
      final second = service.generate(
        electionId: 'election-1',
        candidateId: 'candidate-a',
        voterId: 'voter-1',
        timestamp: ts,
      );

      expect(first, second);
      expect(first.length, 64);
      expect(RegExp(r'^[a-f0-9]+$').hasMatch(first), isTrue);
    });

    test('changes when candidateId changes', () {
      final ts = DateTime.utc(2026, 7, 29, 12, 0, 0);
      final forAlice = service.generate(
        electionId: 'election-1',
        candidateId: 'alice-doc-id',
        voterId: 'voter-1',
        timestamp: ts,
      );
      final forBob = service.generate(
        electionId: 'election-1',
        candidateId: 'bob-doc-id',
        voterId: 'voter-1',
        timestamp: ts,
      );

      expect(forAlice, isNot(equals(forBob)));
    });
  });
}
